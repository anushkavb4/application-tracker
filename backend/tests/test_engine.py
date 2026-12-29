from app.parsing.engine import PatternSpec, parse_captured_job, parse_job


def test_parse_job_prefers_title_company_and_role() -> None:
    patterns = [
        PatternSpec(
            ats="greenhouse",
            kind="ats",
            url_regex=r"jobs\.example\.com/(?P<company>[^/]+)/jobs/(?P<external_id>\d+)",
            title_regex=r"^(?P<role>.+?)\s+at\s+(?P<company>.+?)$",
            priority=10,
        )
    ]

    parsed = parse_job(
        "https://jobs.example.com/acme-inc/jobs/123",
        "Senior Backend Engineer at Acme",
        patterns,
    )

    assert parsed.ats == "greenhouse"
    assert parsed.company == "Acme"
    assert parsed.role == "Senior Backend Engineer"
    assert parsed.external_id == "123"
    assert parsed.sources == {"company": "title", "role": "title", "external_id": "url"}


def test_parse_captured_hints_when_no_url_pattern_matches() -> None:
    parsed = parse_captured_job(
        "https://jobs.example.com/123",
        "Search results",
        {"job_title": "Senior Platform Engineer", "company_name": "Example Corp"},
        [],
    )

    assert parsed.kind == "job_posting"
    assert parsed.role == "Senior Platform Engineer"
    assert parsed.company == "Example Corp"
    assert parsed.sources == {"company": "capture", "role": "capture"}


def test_parse_captured_hints_fill_missing_pattern_fields() -> None:
    pattern = PatternSpec(
        ats="apna", kind="job_board", url_regex=r"apna\.co/job/(?P<external_id>\d+)"
    )

    parsed = parse_job(
        "https://apna.co/job/123",
        "Search results",
        [pattern],
        role_hint="Delivery Associate",
        company_hint="Swiggy",
    )

    assert parsed.ats == "apna"
    assert parsed.external_id == "123"
    assert parsed.role == "Delivery Associate"
    assert parsed.company == "Swiggy"
    assert parsed.sources == {"external_id": "url", "company": "capture", "role": "capture"}


def test_site_specific_title_parsing_corrects_naukri_company() -> None:
    parsed = parse_captured_job(
        "https://www.naukri.com/job-listings-gen-ai-engineer-fractal-analytics-pune-123",
        "Gen AI Engineer - Pune - Fractal Analytics - 1 to 5 years of experience",
        {},
        [],
    )

    assert parsed.ats == "naukri"
    assert parsed.role == "Gen AI Engineer"
    assert parsed.company == "Fractal Analytics"


def test_rooster_title_extracts_company_even_when_role_is_missing() -> None:
    parsed = parse_captured_job(
        "https://rooster.jobs/jobs/714",
        "Hex Wireless Pvt Ltd | Software Developer",
        {},
        [],
    )

    assert parsed.ats == "rooster"
    assert parsed.external_id == "714"
    assert parsed.company == "Hex Wireless Pvt Ltd"
    assert parsed.role == "Software Developer"


def test_indeed_selected_job_id_is_kept_for_deduplication() -> None:
    parsed = parse_captured_job(
        "https://in.indeed.com/l-pune-jobs.html?vjk=abc123",
        "Indeed jobs in Pune",
        {},
        [],
    )

    assert parsed.ats == "indeed"
    assert parsed.external_id == "abc123"


def test_parse_job_returns_unmatched_result() -> None:
    parsed = parse_job("https://example.com/jobs/1", "Unknown", [])

    assert parsed.kind == "unmatched"
    assert parsed.ats is None
    assert parsed.external_id is None


def test_lower_priority_patterns_are_used_as_fallback() -> None:
    patterns = [
        PatternSpec(
            ats="fallback", kind="ats", url_regex=r"example\.com/(?P<role>[^/]+)", priority=100
        ),
        PatternSpec(
            ats="specific",
            kind="ats",
            url_regex=r"example\.com/jobs/(?P<external_id>\d+)",
            priority=10,
        ),
    ]

    parsed = parse_job("https://example.com/jobs/123", None, patterns)

    assert parsed.ats == "specific"
    assert parsed.external_id == "123"
