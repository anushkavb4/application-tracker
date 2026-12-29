import re
from collections.abc import Mapping, MutableSet, Sequence
from dataclasses import dataclass
from typing import Literal
from uuid import UUID
from urllib.parse import urlsplit

from app.parsing.engine import PatternRow, parse_captured_job
from app.parsing.resolver import has_application_identity, resolve

PARSER_VERSION = "intent-candidate-v1"
ParseState = Literal["parsed", "partial", "needs_review"]
ReplayOutcome = Literal["linked", "needs_review", "ignored"]
ReplayAction = Literal["create", "enrich_existing", "merge_duplicate", "review", "ignore"]

_JOB_PATH_RE = re.compile(
    r"/(?:job|jobs|job-listings|viewjob|career|careers|apply|rc/clk)(?:/|[-_]|$)",
    re.IGNORECASE,
)
_JOB_PLATFORM_DOMAINS = (
    "linkedin.com",
    "indeed.com",
    "naukri.com",
    "apna.co",
    "workindia.in",
    "rooster.jobs",
    "glassdoor.com",
    "wellfound.com",
    "greenhouse.io",
    "lever.co",
    "myworkdayjobs.com",
    "ashbyhq.com",
    "smartrecruiters.com",
    "icims.com",
    "taleo.net",
    "jobvite.com",
    "keka.com",
)
_NON_JOB_DOMAINS = ("google.com", "youtube.com", "vidgold.net")


@dataclass(frozen=True)
class ReplayClassification:
    outcome: ReplayOutcome
    action: ReplayAction
    reason: str | None
    dedup_key: str | None = None
    company_name: str | None = None
    role: str | None = None
    ats: str | None = None
    external_id: str | None = None
    parse_state: ParseState | None = None
    proposed_status: str | None = None
    confidence: int | None = None
    application_id: UUID | None = None


def parse_state_for(parsed: object) -> ParseState:
    company = getattr(parsed, "company", None)
    role = getattr(parsed, "role", None)
    external_id = getattr(parsed, "external_id", None)
    if company and role:
        return "parsed"
    if company or role or external_id:
        return "partial"
    return "needs_review"


def looks_like_job_context(url: str) -> bool:
    parts = urlsplit(url)
    host = (parts.hostname or "").casefold()
    if any(host == domain or host.endswith(f".{domain}") for domain in _JOB_PLATFORM_DOMAINS):
        return bool(_JOB_PATH_RE.search(parts.path))
    if any(host == domain or host.endswith(f".{domain}") for domain in _NON_JOB_DOMAINS):
        return bool(_JOB_PATH_RE.search(parts.path))
    return True


def classify_raw_event(
    raw_event: object,
    patterns: Sequence[PatternRow],
    existing_applications: Mapping[str, UUID],
    seen_dedup_keys: MutableSet[str],
) -> ReplayClassification:
    try:
        parsed = parse_captured_job(
            getattr(raw_event, "url"),
            getattr(raw_event, "page_title"),
            getattr(raw_event, "payload"),
            list(patterns),
        )
    except Exception as exc:
        return ReplayClassification(
            outcome="needs_review",
            action="review",
            reason=f"Parser error ({type(exc).__name__}); raw event retained for review.",
            parse_state="needs_review",
        )
    if not has_application_identity(parsed):
        if looks_like_job_context(getattr(raw_event, "url")):
            return ReplayClassification(
                outcome="needs_review",
                action="review",
                reason="Captured Apply intent, but no reliable job identity or metadata was parsed.",
                parse_state="needs_review",
            )
        return ReplayClassification(
            outcome="ignored",
            action="ignore",
            reason="Captured click did not contain a job URL or match a known job platform.",
            parse_state="needs_review",
        )

    resolution = resolve(parsed, getattr(raw_event, "trigger_type"))
    if resolution.dedup_key in seen_dedup_keys:
        action: ReplayAction = "merge_duplicate"
        application_id = existing_applications.get(resolution.dedup_key)
    elif resolution.dedup_key in existing_applications:
        action = "enrich_existing"
        application_id = existing_applications[resolution.dedup_key]
    else:
        action = "create"
        application_id = None
    seen_dedup_keys.add(resolution.dedup_key)

    return ReplayClassification(
        outcome="linked",
        action=action,
        reason=None,
        dedup_key=resolution.dedup_key,
        company_name=parsed.company,
        role=parsed.role,
        ats=parsed.ats,
        external_id=parsed.external_id,
        parse_state=parse_state_for(parsed),
        proposed_status=resolution.status,
        confidence=resolution.confidence,
        application_id=application_id,
    )
