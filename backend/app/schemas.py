from datetime import datetime
from typing import Any, Literal
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, HttpUrl


TriggerType = Literal["intent_click", "ats_nav", "form_submit"]
ParseState = Literal["parsed", "partial", "needs_review"]
EventOutcome = Literal["linked", "needs_review", "ignored"]


class EventIn(BaseModel):
    model_config = ConfigDict(extra="allow")

    client_event_id: str = Field(min_length=1, max_length=128)
    url: HttpUrl
    page_title: str = Field(min_length=1, max_length=2000)
    referrer: HttpUrl | None = None
    trigger_type: TriggerType
    tab_id: int | None = Field(default=None, ge=0)
    nav_chain_id: UUID | None = None
    captured_at: datetime
    payload: dict[str, Any] = Field(default_factory=dict)


class EventBatchIn(BaseModel):
    events: list[EventIn] = Field(min_length=1, max_length=100)


class EventBatchOut(BaseModel):
    accepted: int
    duplicates: int
    applications_created: int
    applications_updated: int
    needs_review: int
    ignored: int


class ApplicationOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    dedup_key: str
    company_name: str | None
    role: str | None
    ats: str | None
    external_id: str | None
    url: str
    status: str
    parse_state: ParseState
    status_source: str
    confidence: int
    first_seen_at: datetime
    last_seen_at: datetime
    applied_at: datetime | None
    notes: str | None


class ApplicationListOut(BaseModel):
    items: list[ApplicationOut]
    total: int
    page: int
    page_size: int


class StatsSummaryOut(BaseModel):
    total: int
    status_counts: dict[str, int]
    applied_count: int
    response_count: int
    response_rate: float
    applications_over_time: list[dict[str, Any]]


class PatternIn(BaseModel):
    ats: str = Field(min_length=1, max_length=128)
    kind: Literal["job_posting", "confirmation", "ats"] = "job_posting"
    url_regex: str = Field(min_length=1, max_length=4000)
    title_regex: str | None = Field(default=None, max_length=4000)
    priority: int = Field(default=100, ge=0, le=10000)
    enabled: bool = True


class PatternOut(PatternIn):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    created_at: datetime


class PatternTestIn(BaseModel):
    url: HttpUrl
    page_title: str | None = Field(default=None, max_length=2000)
    pattern: PatternIn


class UnmatchedOut(BaseModel):
    url: str
    page_title: str
    hit_count: int
    latest_captured_at: datetime


class ReprocessOut(BaseModel):
    raw_events_processed: int
    applications_created: int
    application_events_created: int
    linked_events: int
    needs_review_events: int
    ignored_events: int


class ReplayPreviewItem(BaseModel):
    raw_event_id: UUID
    captured_at: datetime
    trigger_type: TriggerType
    url: str
    page_title: str
    outcome: EventOutcome
    reason: str | None = None
    action: Literal["create", "enrich_existing", "merge_duplicate", "review", "ignore"]
    application_id: UUID | None = None
    dedup_key: str | None = None
    company_name: str | None = None
    role: str | None = None
    ats: str | None = None
    external_id: str | None = None
    parse_state: ParseState | None = None
    proposed_status: str | None = None
    confidence: int | None = None


class ReplayPreviewOut(BaseModel):
    dry_run: Literal[True] = True
    parser_version: str
    raw_events_processed: int
    outcome_counts: dict[str, int]
    action_counts: dict[str, int]
    items: list[ReplayPreviewItem]


class ApplicationPatch(BaseModel):
    status: str | None = Field(default=None, min_length=1, max_length=32)
    company_name: str | None = Field(default=None, max_length=255)
    role: str | None = Field(default=None, max_length=512)
    notes: str | None = Field(default=None, max_length=10000)
