from collections import defaultdict
from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import delete, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.db import get_db
from app.deps import require_api_key
from app.models import Application, ApplicationEvent, ManualOverride, RawEvent, UrlPattern
from app.parsing.engine import PatternSpec, parse_captured_job, parse_job
from app.parsing.resolver import has_application_identity, resolve
from app.schemas import (
    PatternIn,
    PatternOut,
    PatternTestIn,
    ReprocessOut,
    UnmatchedOut,
)

router = APIRouter(prefix="/api/admin", tags=["admin"], dependencies=[Depends(require_api_key)])


@router.get("/patterns", response_model=list[PatternOut])
async def list_patterns(session: AsyncSession = Depends(get_db)) -> list[UrlPattern]:
    return list(
        await session.scalars(
            select(UrlPattern).order_by(UrlPattern.priority, UrlPattern.created_at)
        )
    )


@router.post("/patterns", response_model=PatternOut, status_code=status.HTTP_201_CREATED)
async def create_pattern(
    pattern_in: PatternIn,
    session: AsyncSession = Depends(get_db),
) -> UrlPattern:
    pattern = UrlPattern(**pattern_in.model_dump())
    session.add(pattern)
    await session.commit()
    await session.refresh(pattern)
    return pattern


@router.patch("/patterns/{pattern_id}", response_model=PatternOut)
async def update_pattern(
    pattern_id: str,
    pattern_in: PatternIn,
    session: AsyncSession = Depends(get_db),
) -> UrlPattern:
    pattern = await session.get(UrlPattern, pattern_id)
    if pattern is None:
        raise HTTPException(status_code=404, detail="Pattern not found")
    for key, value in pattern_in.model_dump().items():
        setattr(pattern, key, value)
    await session.commit()
    await session.refresh(pattern)
    return pattern


@router.delete("/patterns/{pattern_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_pattern(pattern_id: str, session: AsyncSession = Depends(get_db)) -> None:
    pattern = await session.get(UrlPattern, pattern_id)
    if pattern is None:
        raise HTTPException(status_code=404, detail="Pattern not found")
    await session.delete(pattern)
    await session.commit()


@router.post("/patterns/test")
async def test_pattern(pattern_in: PatternTestIn) -> dict[str, object]:
    pattern = PatternSpec(**pattern_in.pattern.model_dump())
    parsed = parse_job(str(pattern_in.url), pattern_in.page_title, [pattern])
    return {
        "matched": parsed.kind != "unmatched",
        "parsed": {
            "ats": parsed.ats,
            "kind": parsed.kind,
            "company": parsed.company,
            "role": parsed.role,
            "external_id": parsed.external_id,
            "sources": parsed.sources,
        },
    }


@router.get("/unmatched", response_model=list[UnmatchedOut])
async def unmatched(session: AsyncSession = Depends(get_db)) -> list[UnmatchedOut]:
    patterns = list(
        await session.scalars(
            select(UrlPattern).where(UrlPattern.enabled.is_(True)).order_by(UrlPattern.priority)
        )
    )
    raw_events = list(await session.scalars(select(RawEvent).order_by(RawEvent.captured_at)))
    grouped: dict[tuple[str, str], list[datetime]] = defaultdict(list)

    for raw_event in raw_events:
        parsed = parse_captured_job(
            raw_event.url, raw_event.page_title, raw_event.payload, patterns
        )
        if parsed.kind == "unmatched":
            grouped[(raw_event.url, raw_event.page_title)].append(raw_event.captured_at)

    return [
        UnmatchedOut(
            url=url,
            page_title=page_title,
            hit_count=len(timestamps),
            latest_captured_at=max(timestamps),
        )
        for (url, page_title), timestamps in sorted(
            grouped.items(), key=lambda item: max(item[1]), reverse=True
        )
    ]


@router.post("/reprocess", response_model=ReprocessOut)
async def reprocess(session: AsyncSession = Depends(get_db)) -> ReprocessOut:
    async with session.begin():
        raw_events = list(
            await session.scalars(
                select(RawEvent).order_by(RawEvent.captured_at, RawEvent.received_at)
            )
        )
        patterns = list(
            await session.scalars(
                select(UrlPattern).where(UrlPattern.enabled.is_(True)).order_by(UrlPattern.priority)
            )
        )
        overrides = {
            override.dedup_key: override
            for override in await session.scalars(select(ManualOverride))
        }

        await session.execute(delete(ApplicationEvent))
        await session.execute(delete(Application))

        applications_created = 0
        application_events_created = 0
        applications_by_key: dict[str, Application] = {}

        for raw_event in raw_events:
            parsed = parse_captured_job(
                raw_event.url, raw_event.page_title, raw_event.payload, patterns
            )
            if not has_application_identity(parsed):
                continue
            resolution = resolve(parsed, raw_event.trigger_type)
            application = applications_by_key.get(resolution.dedup_key)
            if application is None:
                application = Application(
                    dedup_key=resolution.dedup_key,
                    company_name=parsed.company,
                    role=parsed.role,
                    ats=parsed.ats,
                    external_id=parsed.external_id,
                    url=raw_event.url,
                    status=resolution.status,
                    status_source=resolution.status_source,
                    confidence=resolution.confidence,
                    first_seen_at=raw_event.captured_at,
                    last_seen_at=raw_event.captured_at,
                    applied_at=(raw_event.captured_at if resolution.status == "applied" else None),
                )
                session.add(application)
                await session.flush()
                applications_by_key[resolution.dedup_key] = application
                applications_created += 1
            else:
                application.last_seen_at = max(application.last_seen_at, raw_event.captured_at)
                application.confidence = max(application.confidence, resolution.confidence)
                if resolution.status == "applied" and application.status == "viewed":
                    application.status = "applied"
                    application.applied_at = application.applied_at or raw_event.captured_at

            override = overrides.get(resolution.dedup_key)
            if override:
                application.status_source = "manual"
                if override.status is not None:
                    application.status = override.status
                    if override.status == "applied" and application.applied_at is None:
                        application.applied_at = raw_event.captured_at
                if override.company_name is not None:
                    application.company_name = override.company_name
                if override.role is not None:
                    application.role = override.role
                if override.notes is not None:
                    application.notes = override.notes

            session.add(
                ApplicationEvent(
                    application_id=application.id,
                    raw_event_id=raw_event.id,
                    status=application.status,
                    confidence=application.confidence,
                    source=application.status_source,
                    occurred_at=raw_event.captured_at,
                )
            )
            application_events_created += 1

    return ReprocessOut(
        raw_events_processed=len(raw_events),
        applications_created=applications_created,
        application_events_created=application_events_created,
    )
