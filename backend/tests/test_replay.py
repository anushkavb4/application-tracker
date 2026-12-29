from datetime import datetime, timezone
from types import SimpleNamespace
from uuid import uuid4

from app.parsing.engine import parse_captured_job
from app.parsing.replay import classify_raw_event, parse_state_for
from app.parsing.resolver import resolve


def event(url: str, title: str = "Job listing") -> SimpleNamespace:
    return SimpleNamespace(
        id=uuid4(),
        url=url,
        page_title=title,
        payload={},
        trigger_type="intent_click",
        captured_at=datetime.now(timezone.utc),
    )


def test_classifies_parsed_naukri_event_as_linked_candidate() -> None:
    raw_event = event(
        "https://www.naukri.com/job-listings-gen-ai-engineer-fractal-analytics-pune-123",
        "Gen AI Engineer - Pune - Fractal Analytics - 1 to 5 years of experience",
    )

    result = classify_raw_event(raw_event, [], {}, set())

    assert result.outcome == "linked"
    assert result.action == "create"
    assert result.company_name == "Fractal Analytics"
    assert result.role == "Gen AI Engineer"
    assert result.parse_state == "parsed"
    assert result.proposed_status == "intent"


def test_classifies_id_only_indeed_event_as_partial_and_merges_repeat() -> None:
    url = "https://in.indeed.com/jobs?q=engineer&vjk=abc123"
    first = classify_raw_event(event(url), [], {}, set())
    seen = {first.dedup_key} if first.dedup_key else set()
    second = classify_raw_event(event(url), [], {}, seen)

    assert first.outcome == "linked"
    assert first.parse_state == "partial"
    assert first.external_id == "abc123"
    assert second.action == "merge_duplicate"


def test_classifies_uncertain_job_and_irrelevant_click_separately() -> None:
    needs_review = classify_raw_event(
        event("https://getlokalapp.com/jobs/jobs-in-pune"), [], {}, set()
    )
    ignored = classify_raw_event(event("https://www.youtube.com/watch?v=example"), [], {}, set())

    assert needs_review.outcome == "needs_review"
    assert needs_review.reason
    assert ignored.outcome == "ignored"
    assert ignored.reason


def test_parser_error_keeps_event_in_review(monkeypatch) -> None:
    import app.parsing.replay as replay

    def fail_parse(*_args, **_kwargs):
        raise RuntimeError("broken parser")

    monkeypatch.setattr(replay, "parse_captured_job", fail_parse)
    result = classify_raw_event(event("https://jobs.example.com/job/1"), [], {}, set())

    assert result.outcome == "needs_review"
    assert "RuntimeError" in (result.reason or "")


def test_parse_state_and_intent_status_are_independent() -> None:
    parsed = parse_captured_job(
        "https://example.com/jobs/1",
        "Listing",
        {"company_name": "Acme"},
        [],
    )

    assert parse_state_for(parsed) == "partial"
    assert resolve(parsed, "intent_click").status == "intent"
    assert resolve(parsed, "form_submit").status == "applied"
