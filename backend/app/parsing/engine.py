import logging
import re
from collections.abc import Mapping
from dataclasses import dataclass, field, replace
from typing import Protocol
from urllib.parse import parse_qs, urlsplit

from app.parsing.normalize import clean_title_fragment, deslugify

logger = logging.getLogger(__name__)


class PatternRow(Protocol):
    ats: str
    kind: str
    url_regex: str
    title_regex: str | None
    priority: int
    enabled: bool


@dataclass(frozen=True)
class ParsedJob:
    url: str
    ats: str | None = None
    kind: str = "unmatched"
    company: str | None = None
    role: str | None = None
    external_id: str | None = None
    sources: dict[str, str] = field(default_factory=dict)


@dataclass(frozen=True)
class PatternSpec:
    ats: str
    kind: str
    url_regex: str
    title_regex: str | None = None
    priority: int = 100
    enabled: bool = True


def _compile(pattern: str, label: str) -> re.Pattern[str] | None:
    try:
        return re.compile(pattern, re.IGNORECASE)
    except re.error:
        logger.warning("Skipping invalid %s regex: %s", label, pattern)
        return None


def _first_group(match: re.Match[str], name: str) -> str | None:
    try:
        value = match.group(name)
    except (IndexError, KeyError):
        return None
    return clean_title_fragment(value)


def _clean_hint(value: str | None, max_length: int) -> str | None:
    if not value:
        return None
    cleaned = re.sub(r"\s+", " ", value).strip()
    return cleaned[:max_length] or None


def parse_job(
    url: str,
    page_title: str | None,
    patterns: list[PatternRow],
    *,
    role_hint: str | None = None,
    company_hint: str | None = None,
    external_id_hint: str | None = None,
) -> ParsedJob:
    captured_role = _clean_hint(role_hint, 512)
    captured_company = _clean_hint(company_hint, 255)
    captured_external_id = _clean_hint(external_id_hint, 255)
    ordered_patterns = sorted(
        (pattern for pattern in patterns if pattern.enabled),
        key=lambda pattern: pattern.priority,
    )

    for pattern in ordered_patterns:
        url_re = _compile(pattern.url_regex, "URL")
        if url_re is None:
            continue
        url_match = url_re.search(url)
        if url_match is None:
            continue

        company = _first_group(url_match, "company")
        role = _first_group(url_match, "role")
        external_id = _first_group(url_match, "external_id")
        sources: dict[str, str] = {}

        if company:
            sources["company"] = "url"
        if role:
            sources["role"] = "url"
        if external_id:
            sources["external_id"] = "url"

        if page_title and pattern.title_regex:
            title_re = _compile(pattern.title_regex, "title")
            title_match = title_re.search(page_title) if title_re else None
            if title_match:
                title_company = _first_group(title_match, "company")
                title_role = _first_group(title_match, "role")
                if title_company:
                    company = title_company
                    sources["company"] = "title"
                if title_role:
                    role = title_role
                    sources["role"] = "title"

        if role is None:
            role = deslugify(_first_group(url_match, "role"))
        if captured_company:
            company = captured_company
            sources["company"] = "capture"
        if captured_role:
            role = captured_role
            sources["role"] = "capture"
        if captured_external_id:
            external_id = captured_external_id
            sources["external_id"] = "capture"

        return ParsedJob(
            url=url,
            ats=pattern.ats,
            kind=pattern.kind,
            company=company,
            role=role,
            external_id=external_id,
            sources=sources,
        )

    return ParsedJob(
        url=url,
        kind="job_posting"
        if captured_company or captured_role or captured_external_id
        else "unmatched",
        company=captured_company,
        role=captured_role,
        external_id=captured_external_id,
        sources={
            key: "capture"
            for key, value in (
                ("company", captured_company),
                ("role", captured_role),
                ("external_id", captured_external_id),
            )
            if value
        },
    )


def _infer_site_hints(
    url: str, page_title: str | None
) -> tuple[str | None, str | None, str | None, str | None, str | None]:
    parts = urlsplit(url)
    host = (parts.hostname or "").casefold()
    title = (page_title or "").strip()

    if host.endswith("naukri.com"):
        segments = [segment.strip() for segment in re.split(r"\s+-\s+", title) if segment.strip()]
        if len(segments) >= 4 and re.search(
            r"\d+\s+to\s+\d+\s+years?", segments[-1], re.IGNORECASE
        ):
            return segments[0], segments[-2], None, "naukri", "job_board"

    if host.endswith("rooster.jobs"):
        segments = [segment.strip() for segment in title.split("|") if segment.strip()]
        if len(segments) >= 2:
            external_id = parts.path.rstrip("/").rsplit("/", 1)[-1] or None
            return segments[-1], segments[0], external_id, "rooster", "job_board"

    if host.endswith("indeed.com"):
        job_id = parse_qs(parts.query).get("vjk", [None])[0]
        if job_id:
            return None, None, job_id, "indeed", "aggregator"

    return None, None, None, None, None


def parse_captured_job(
    url: str,
    page_title: str | None,
    payload: Mapping[str, object],
    patterns: list[PatternRow],
) -> ParsedJob:
    inferred_role, inferred_company, inferred_id, inferred_ats, inferred_kind = _infer_site_hints(
        url, page_title
    )
    role = payload.get("job_title")
    company = payload.get("company_name")
    external_id = payload.get("external_id")
    parsed = parse_job(
        url,
        page_title,
        patterns,
        role_hint=role if isinstance(role, str) else inferred_role,
        company_hint=company if isinstance(company, str) else inferred_company,
        external_id_hint=external_id if isinstance(external_id, str) else inferred_id,
    )
    if inferred_ats and parsed.ats is None:
        parsed = replace(parsed, ats=inferred_ats, kind=inferred_kind or parsed.kind)
    return parsed
