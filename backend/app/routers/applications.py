from datetime import date, datetime, time, timezone
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import Select, asc, desc, func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.db import get_db
from app.deps import require_api_key
from app.models import Application, ApplicationEvent, ManualOverride
from app.schemas import ApplicationListOut, ApplicationOut, ApplicationPatch, ParseState

router = APIRouter(
    prefix="/api/applications", tags=["applications"], dependencies=[Depends(require_api_key)]
)

_SORT_COLUMNS = {
    "first_seen_at": Application.first_seen_at,
    "last_seen_at": Application.last_seen_at,
    "status": Application.status,
    "company": Application.company_name,
    "role": Application.role,
    "confidence": Application.confidence,
}


def _apply_filters(
    statement: Select,
    status_filter: str | None,
    ats: str | None,
    company: str | None,
    query: str | None,
    date_from: date | None,
    date_to: date | None,
    parse_state: ParseState | None = None,
) -> Select:
    if status_filter:
        statement = statement.where(Application.status == status_filter)
    if ats:
        statement = statement.where(Application.ats.ilike(ats))
    if company:
        statement = statement.where(Application.company_name.ilike(f"%{company}%"))
    if query:
        search = f"%{query}%"
        statement = statement.where(
            or_(
                Application.company_name.ilike(search),
                Application.role.ilike(search),
                Application.url.ilike(search),
            )
        )
    if parse_state:
        statement = statement.where(Application.parse_state == parse_state)
    if date_from:
        statement = statement.where(
            Application.first_seen_at >= datetime.combine(date_from, time.min, tzinfo=timezone.utc)
        )
    if date_to:
        statement = statement.where(
            Application.first_seen_at < datetime.combine(date_to, time.max, tzinfo=timezone.utc)
        )
    return statement


@router.get("", response_model=ApplicationListOut)
async def list_applications(
    status_filter: str | None = Query(default=None, alias="status"),
    ats: str | None = None,
    company: str | None = None,
    q: str | None = None,
    date_from: date | None = None,
    date_to: date | None = None,
    parse_state: ParseState | None = None,
    sort: str = Query(default="last_seen_at"),
    order: str = Query(default="desc", pattern="^(asc|desc)$"),
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=25, ge=1, le=100),
    session: AsyncSession = Depends(get_db),
) -> ApplicationListOut:
    if sort not in _SORT_COLUMNS:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="Unsupported sort field"
        )

    filtered = _apply_filters(
        select(Application), status_filter, ats, company, q, date_from, date_to, parse_state
    )
    total = await session.scalar(select(func.count()).select_from(filtered.subquery()))
    sort_column = _SORT_COLUMNS[sort]
    sort_expression = asc(sort_column) if order == "asc" else desc(sort_column)
    rows = await session.scalars(
        filtered.order_by(sort_expression, Application.id)
        .offset((page - 1) * page_size)
        .limit(page_size)
    )

    return ApplicationListOut(
        items=list(rows),
        total=total or 0,
        page=page,
        page_size=page_size,
    )


@router.patch("/{application_id}", response_model=ApplicationOut)
async def update_application(
    application_id: UUID,
    patch: ApplicationPatch,
    session: AsyncSession = Depends(get_db),
) -> Application:
    async with session.begin():
        application = await session.get(Application, application_id)
        if application is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND, detail="Application not found"
            )

        changes = patch.model_dump(exclude_unset=True)
        previous_status = application.status
        for field, value in changes.items():
            setattr(application, field, value)
        if any(field in changes for field in ("company_name", "role")):
            if application.company_name and application.role:
                application.parse_state = "parsed"
            elif application.company_name or application.role or application.external_id:
                application.parse_state = "partial"
            else:
                application.parse_state = "needs_review"

        application.status_source = "manual"
        override = await session.scalar(
            select(ManualOverride).where(ManualOverride.dedup_key == application.dedup_key)
        )
        if override is None:
            override = ManualOverride(dedup_key=application.dedup_key)
            session.add(override)

        for field in ("status", "company_name", "role", "notes"):
            if field in changes:
                setattr(override, field, changes[field])

        if "status" in changes and changes["status"] != previous_status:
            if changes["status"] == "applied" and application.applied_at is None:
                application.applied_at = application.last_seen_at
            session.add(
                ApplicationEvent(
                    application_id=application.id,
                    status=application.status,
                    confidence=application.confidence,
                    source="manual",
                    occurred_at=application.last_seen_at,
                )
            )

        await session.flush()
        return application


@router.get("/{application_id}", response_model=ApplicationOut)
async def get_application(
    application_id: UUID,
    session: AsyncSession = Depends(get_db),
) -> Application:
    application = await session.get(Application, application_id)
    if application is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Application not found")
    return application
