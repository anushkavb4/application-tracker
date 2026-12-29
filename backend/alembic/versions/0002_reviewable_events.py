"""add reviewable event outcomes and application parse state

Revision ID: 0002_reviewable_events
Revises: 0001_initial
"""

from collections.abc import Sequence

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

revision: str = "0002_reviewable_events"
down_revision: str | None = "0001_initial"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column(
        "applications",
        sa.Column("parse_state", sa.String(16), nullable=True),
    )
    op.execute(
        "UPDATE applications SET parse_state = CASE "
        "WHEN company_name IS NOT NULL AND role IS NOT NULL THEN 'parsed' "
        "WHEN company_name IS NOT NULL OR role IS NOT NULL OR external_id IS NOT NULL THEN 'partial' "
        "ELSE 'needs_review' END"
    )
    op.alter_column("applications", "parse_state", nullable=False, server_default="needs_review")
    op.create_check_constraint(
        "ck_applications_parse_state",
        "applications",
        "parse_state IN ('parsed', 'partial', 'needs_review')",
    )

    op.create_table(
        "raw_event_dispositions",
        sa.Column(
            "raw_event_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("raw_events.id", ondelete="CASCADE"),
            primary_key=True,
        ),
        sa.Column(
            "application_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("applications.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column("outcome", sa.String(16), nullable=False),
        sa.Column("reason", sa.Text()),
        sa.Column(
            "parser_version",
            sa.String(64),
            nullable=False,
            server_default="intent-candidate-v1",
        ),
        sa.Column(
            "updated_at",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
        sa.CheckConstraint(
            "outcome IN ('linked', 'needs_review', 'ignored')",
            name="ck_raw_event_dispositions_outcome",
        ),
    )
    op.create_index(
        "ix_raw_event_dispositions_outcome",
        "raw_event_dispositions",
        ["outcome"],
    )


def downgrade() -> None:
    op.drop_index("ix_raw_event_dispositions_outcome", table_name="raw_event_dispositions")
    op.drop_table("raw_event_dispositions")
    op.drop_constraint("ck_applications_parse_state", "applications", type_="check")
    op.drop_column("applications", "parse_state")
