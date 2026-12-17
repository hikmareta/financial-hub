CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "username" VARCHAR(120) NOT NULL,
    "email" VARCHAR(254),
    "password_hash" VARCHAR(255) NOT NULL,
    "status" VARCHAR(32) NOT NULL DEFAULT 'ACTIVE',
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "roles" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "code" VARCHAR(80) NOT NULL,
    "name" VARCHAR(160) NOT NULL,
    "description" VARCHAR(500),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "roles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "permissions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "code" VARCHAR(120) NOT NULL,
    "description" VARCHAR(500),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "permissions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_roles" (
    "user_id" UUID NOT NULL,
    "role_id" UUID NOT NULL,
    "valid_from" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "valid_until" TIMESTAMPTZ(6),

    CONSTRAINT "user_roles_pkey" PRIMARY KEY ("user_id","role_id")
);

-- CreateTable
CREATE TABLE "role_permissions" (
    "role_id" UUID NOT NULL,
    "permission_id" UUID NOT NULL,

    CONSTRAINT "role_permissions_pkey" PRIMARY KEY ("role_id","permission_id")
);

-- CreateTable
CREATE TABLE "sessions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "token_hash" VARCHAR(128) NOT NULL,
    "csrf_token_hash" VARCHAR(128) NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "last_seen_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "revoked_at" TIMESTAMPTZ(6),

    CONSTRAINT "sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "break_glass_requests" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "actor_id" UUID NOT NULL,
    "reviewer_id" UUID,
    "case_ref" VARCHAR(160) NOT NULL,
    "reason" VARCHAR(2000) NOT NULL,
    "scope" JSONB NOT NULL,
    "status" VARCHAR(32) NOT NULL DEFAULT 'REQUESTED',
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "reviewed_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "break_glass_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fiscal_years" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "year" INTEGER NOT NULL,
    "start_date" DATE NOT NULL,
    "end_date" DATE NOT NULL,
    "status" VARCHAR(32) NOT NULL DEFAULT 'DRAFT',
    "calendar_code" VARCHAR(80) NOT NULL DEFAULT 'PILOT',
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "fiscal_years_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fiscal_periods" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "fiscal_year_id" UUID NOT NULL,
    "code" VARCHAR(32) NOT NULL,
    "start_date" DATE NOT NULL,
    "end_date" DATE NOT NULL,

    CONSTRAINT "fiscal_periods_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "currencies" (
    "code" VARCHAR(3) NOT NULL,
    "name" VARCHAR(80) NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "currencies_pkey" PRIMARY KEY ("code")
);

-- CreateTable
CREATE TABLE "fiscal_budget_codes" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "fiscal_year_id" UUID NOT NULL,
    "code" VARCHAR(160) NOT NULL,
    "label" VARCHAR(255) NOT NULL,
    "level" VARCHAR(80) NOT NULL,
    "parent_id" UUID,

    CONSTRAINT "fiscal_budget_codes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "budget_code_paths" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "fiscal_year_id" UUID NOT NULL,
    "canonical_path" VARCHAR(1000) NOT NULL,
    "raw_path" VARCHAR(2000),
    "path_inherited" BOOLEAN NOT NULL DEFAULT false,
    "context_source_rows" JSONB,
    "provenance" JSONB,

    CONSTRAINT "budget_code_paths_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "budget_dimensions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "fiscal_year_id" UUID NOT NULL,
    "path_id" UUID NOT NULL,
    "currency_code" VARCHAR(3) NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "budget_dimensions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "data_sources" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "source_system" VARCHAR(120) NOT NULL,
    "source_name" VARCHAR(255) NOT NULL,
    "source_kind" VARCHAR(64) NOT NULL,
    "checksum_sha256" VARCHAR(64) NOT NULL,
    "filename" VARCHAR(255),
    "parser_version" VARCHAR(80),
    "disposition" VARCHAR(64) NOT NULL DEFAULT 'STAGING_ONLY',
    "provenance" JSONB,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "data_sources_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "budget_lines" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "dimension_id" UUID NOT NULL,
    "source_id" UUID,
    "initial_amount" DECIMAL(24,6) NOT NULL,
    "effective_date" DATE NOT NULL,
    "status" VARCHAR(32) NOT NULL DEFAULT 'ACTIVE',
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "budget_lines_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "budget_revisions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "budget_line_id" UUID NOT NULL,
    "source_id" UUID,
    "sequence" INTEGER NOT NULL,
    "before_amount" DECIMAL(24,6) NOT NULL,
    "delta" DECIMAL(24,6) NOT NULL,
    "after_amount" DECIMAL(24,6) NOT NULL,
    "reason" VARCHAR(2000) NOT NULL,
    "status" VARCHAR(32) NOT NULL DEFAULT 'DRAFT',
    "approved_by" UUID,
    "approved_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "budget_revisions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "opening_balance_records" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "dimension_id" UUID NOT NULL,
    "source_id" UUID,
    "amount" DECIMAL(24,6) NOT NULL,
    "as_of_date" DATE NOT NULL,
    "status" VARCHAR(32) NOT NULL DEFAULT 'DRAFT',
    "reason" VARCHAR(2000),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "opening_balance_records_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "budget_reporting_scopes" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "dimension_id" UUID NOT NULL,
    "period_code" VARCHAR(32),
    "filter_definition" JSONB NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "budget_reporting_scopes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "realization_coverages" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "source_id" UUID,
    "period_start" DATE,
    "period_end" DATE,
    "as_of" TIMESTAMPTZ(6),
    "basis" VARCHAR(120) NOT NULL,
    "coverage_status" VARCHAR(32) NOT NULL,
    "completeness" VARCHAR(2000),
    "scope" JSONB NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "realization_coverages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transactions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "fiscal_year_id" UUID NOT NULL,
    "dimension_id" UUID NOT NULL,
    "source_id" UUID,
    "source_system" VARCHAR(120) NOT NULL,
    "source_transaction_id" VARCHAR(255) NOT NULL,
    "transaction_date" DATE NOT NULL,
    "reporting_period" VARCHAR(32),
    "currency_code" VARCHAR(3) NOT NULL,
    "amount" DECIMAL(24,6) NOT NULL,
    "transaction_kind" VARCHAR(32) NOT NULL,
    "description" VARCHAR(4000),
    "document_number" VARCHAR(255),
    "source_reference" VARCHAR(255),
    "function_attribute" VARCHAR(255),
    "status" VARCHAR(32) NOT NULL DEFAULT 'DRAFT',
    "created_by" UUID,
    "verified_by" UUID,
    "verified_at" TIMESTAMPTZ(6),
    "reversal_of_id" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "transactions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transaction_status_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "transaction_id" UUID NOT NULL,
    "from_status" VARCHAR(32),
    "to_status" VARCHAR(32) NOT NULL,
    "actor_id" UUID,
    "reason" VARCHAR(2000),
    "occurred_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "transaction_status_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "realization_summaries" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "coverage_id" UUID NOT NULL,
    "dimension_id" UUID NOT NULL,
    "source_id" UUID,
    "snapshot_id" VARCHAR(255) NOT NULL,
    "as_of" TIMESTAMPTZ(6) NOT NULL,
    "reported_amount" DECIMAL(24,6),
    "currency_code" VARCHAR(3) NOT NULL,
    "quality_status" VARCHAR(32) NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "realization_summaries_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "summary_coverage_links" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "summary_id" UUID NOT NULL,
    "coverage_id" UUID NOT NULL,
    "source_row" VARCHAR(255),
    "evidence" JSONB,

    CONSTRAINT "summary_coverage_links_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "commitments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "dimension_id" UUID NOT NULL,
    "source_id" UUID,
    "source_system" VARCHAR(120),
    "source_reference" VARCHAR(255),
    "initial_amount" DECIMAL(24,6) NOT NULL,
    "currency_code" VARCHAR(3) NOT NULL,
    "status" VARCHAR(32) NOT NULL DEFAULT 'DRAFT',
    "description" VARCHAR(4000),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "commitments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "commitment_amount_adjustments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "commitment_id" UUID NOT NULL,
    "before_amount" DECIMAL(24,6) NOT NULL,
    "delta" DECIMAL(24,6) NOT NULL,
    "after_amount" DECIMAL(24,6) NOT NULL,
    "reason" VARCHAR(2000) NOT NULL,
    "actor_id" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "commitment_amount_adjustments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "commitment_status_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "commitment_id" UUID NOT NULL,
    "from_status" VARCHAR(32),
    "to_status" VARCHAR(32) NOT NULL,
    "actor_id" UUID,
    "reason" VARCHAR(2000),
    "occurred_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "commitment_status_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "commitment_fulfillments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "commitment_id" UUID NOT NULL,
    "transaction_id" UUID,
    "summary_id" UUID,
    "amount" DECIMAL(24,6) NOT NULL,
    "fulfillment_kind" VARCHAR(32) NOT NULL,
    "reason" VARCHAR(2000),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "commitment_fulfillments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "import_batches" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "source_id" UUID,
    "uploaded_by" UUID,
    "checksum_sha256" VARCHAR(64) NOT NULL,
    "profile_code" VARCHAR(120) NOT NULL,
    "profile_version" VARCHAR(40) NOT NULL,
    "explicit_target_type" VARCHAR(64),
    "status" VARCHAR(32) NOT NULL DEFAULT 'UPLOADED',
    "total_rows" INTEGER NOT NULL DEFAULT 0,
    "valid_rows" INTEGER NOT NULL DEFAULT 0,
    "warning_rows" INTEGER NOT NULL DEFAULT 0,
    "error_rows" INTEGER NOT NULL DEFAULT 0,
    "quarantine_rows" INTEGER NOT NULL DEFAULT 0,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "committed_at" TIMESTAMPTZ(6),

    CONSTRAINT "import_batches_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "import_rows" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "batch_id" UUID NOT NULL,
    "source_sheet_name" VARCHAR(255),
    "source_row_number" INTEGER NOT NULL,
    "raw_payload" JSONB NOT NULL,
    "raw_cell_types" JSONB,
    "normalized_payload" JSONB,
    "source_row_type" VARCHAR(64),
    "snapshot_row_fingerprint" VARCHAR(128),
    "semantic_fingerprint" VARCHAR(128),
    "validation_status" VARCHAR(32) NOT NULL DEFAULT 'PENDING',
    "coverage_status" VARCHAR(32),
    "findings" JSONB,
    "target_type" VARCHAR(64),
    "committed_at" TIMESTAMPTZ(6),

    CONSTRAINT "import_rows_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "import_row_targets" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "import_row_id" UUID NOT NULL,
    "target_type" VARCHAR(64) NOT NULL,
    "target_id" UUID,
    "result_status" VARCHAR(32) NOT NULL,
    "result_reason" VARCHAR(2000),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "import_row_targets_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "reconciliation_runs" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "source_id" UUID,
    "import_batch_id" UUID,
    "fiscal_year_id" UUID,
    "basis" VARCHAR(120) NOT NULL,
    "scope" JSONB NOT NULL,
    "status" VARCHAR(32) NOT NULL DEFAULT 'CREATED',
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "reconciliation_runs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "reconciliation_matches" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "run_id" UUID NOT NULL,
    "source_key" VARCHAR(255) NOT NULL,
    "target_key" VARCHAR(255),
    "transaction_id" UUID,
    "summary_id" UUID,
    "variance" DECIMAL(24,6),
    "disposition" VARCHAR(32) NOT NULL DEFAULT 'OPEN',
    "evidence" JSONB,

    CONSTRAINT "reconciliation_matches_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "historical_migrations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "import_batch_id" UUID,
    "source_id" UUID,
    "inventory_ref" VARCHAR(255) NOT NULL,
    "scope" JSONB NOT NULL,
    "completeness" VARCHAR(2000),
    "decision" VARCHAR(64) NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "historical_migrations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "documents" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "classification" VARCHAR(64) NOT NULL DEFAULT 'INTERNAL_SENSITIVE',
    "owner_scope" JSONB NOT NULL,
    "current_version_id" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "documents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "document_versions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "document_id" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "object_key" VARCHAR(1000) NOT NULL,
    "checksum_sha256" VARCHAR(64) NOT NULL,
    "size_bytes" BIGINT NOT NULL,
    "mime_type" VARCHAR(160) NOT NULL,
    "original_filename" VARCHAR(255),
    "scan_status" VARCHAR(32) NOT NULL DEFAULT 'QUARANTINED',
    "parser_version" VARCHAR(80),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "document_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "document_access_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "document_id" UUID NOT NULL,
    "version_id" UUID,
    "actor_id" UUID,
    "action" VARCHAR(32) NOT NULL,
    "occurred_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "document_access_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transaction_documents" (
    "transaction_id" UUID NOT NULL,
    "document_id" UUID NOT NULL,

    CONSTRAINT "transaction_documents_pkey" PRIMARY KEY ("transaction_id","document_id")
);

-- CreateTable
CREATE TABLE "commitment_documents" (
    "commitment_id" UUID NOT NULL,
    "document_id" UUID NOT NULL,

    CONSTRAINT "commitment_documents_pkey" PRIMARY KEY ("commitment_id","document_id")
);

-- CreateTable
CREATE TABLE "budget_line_documents" (
    "budget_line_id" UUID NOT NULL,
    "document_id" UUID NOT NULL,

    CONSTRAINT "budget_line_documents_pkey" PRIMARY KEY ("budget_line_id","document_id")
);

-- CreateTable
CREATE TABLE "budget_revision_documents" (
    "revision_id" UUID NOT NULL,
    "document_id" UUID NOT NULL,

    CONSTRAINT "budget_revision_documents_pkey" PRIMARY KEY ("revision_id","document_id")
);

-- CreateTable
CREATE TABLE "import_documents" (
    "import_batch_id" UUID NOT NULL,
    "document_id" UUID NOT NULL,

    CONSTRAINT "import_documents_pkey" PRIMARY KEY ("import_batch_id","document_id")
);

-- CreateTable
CREATE TABLE "fiscal_year_documents" (
    "fiscal_year_id" UUID NOT NULL,
    "document_id" UUID NOT NULL,

    CONSTRAINT "fiscal_year_documents_pkey" PRIMARY KEY ("fiscal_year_id","document_id")
);

-- CreateTable
CREATE TABLE "correction_requests" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "fiscal_year_id" UUID NOT NULL,
    "requester_id" UUID NOT NULL,
    "authorizer_id" UUID,
    "executor_id" UUID,
    "reason" VARCHAR(2000) NOT NULL,
    "status" VARCHAR(32) NOT NULL DEFAULT 'REQUESTED',
    "requested_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "authorized_at" TIMESTAMPTZ(6),
    "applied_at" TIMESTAMPTZ(6),
    "relocked_at" TIMESTAMPTZ(6),

    CONSTRAINT "correction_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "correction_targets" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "correction_id" UUID NOT NULL,
    "target_type" VARCHAR(80) NOT NULL,
    "target_id" UUID NOT NULL,
    "before_snapshot" JSONB NOT NULL,
    "after_snapshot" JSONB NOT NULL,

    CONSTRAINT "correction_targets_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_events" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "actor_id" UUID,
    "action" VARCHAR(120) NOT NULL,
    "entity_type" VARCHAR(120) NOT NULL,
    "entity_id" UUID,
    "request_id" VARCHAR(120),
    "correlation_id" VARCHAR(120),
    "old_snapshot" JSONB,
    "new_snapshot" JSONB,
    "metadata" JSONB,
    "occurred_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "correction_id" UUID,

    CONSTRAINT "audit_events_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_username_key" ON "users"("username");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE INDEX "users_status_idx" ON "users"("status");

-- CreateIndex
CREATE UNIQUE INDEX "roles_code_key" ON "roles"("code");

-- CreateIndex
CREATE UNIQUE INDEX "permissions_code_key" ON "permissions"("code");

-- CreateIndex
CREATE INDEX "user_roles_role_id_idx" ON "user_roles"("role_id");

-- CreateIndex
CREATE UNIQUE INDEX "sessions_token_hash_key" ON "sessions"("token_hash");

-- CreateIndex
CREATE INDEX "sessions_user_id_expires_at_idx" ON "sessions"("user_id", "expires_at");

-- CreateIndex
CREATE INDEX "sessions_revoked_at_idx" ON "sessions"("revoked_at");

-- CreateIndex
CREATE INDEX "break_glass_requests_actor_id_status_expires_at_idx" ON "break_glass_requests"("actor_id", "status", "expires_at");

-- CreateIndex
CREATE UNIQUE INDEX "fiscal_years_year_key" ON "fiscal_years"("year");

-- CreateIndex
CREATE INDEX "fiscal_years_status_idx" ON "fiscal_years"("status");

-- CreateIndex
CREATE INDEX "fiscal_periods_fiscal_year_id_start_date_end_date_idx" ON "fiscal_periods"("fiscal_year_id", "start_date", "end_date");

-- CreateIndex
CREATE UNIQUE INDEX "fiscal_periods_fiscal_year_id_code_key" ON "fiscal_periods"("fiscal_year_id", "code");

-- CreateIndex
CREATE INDEX "fiscal_budget_codes_parent_id_idx" ON "fiscal_budget_codes"("parent_id");

-- CreateIndex
CREATE UNIQUE INDEX "fiscal_budget_codes_fiscal_year_id_code_key" ON "fiscal_budget_codes"("fiscal_year_id", "code");

-- CreateIndex
CREATE INDEX "budget_code_paths_fiscal_year_id_idx" ON "budget_code_paths"("fiscal_year_id");

-- CreateIndex
CREATE UNIQUE INDEX "budget_code_paths_fiscal_year_id_canonical_path_key" ON "budget_code_paths"("fiscal_year_id", "canonical_path");

-- CreateIndex
CREATE INDEX "budget_dimensions_fiscal_year_id_currency_code_path_id_idx" ON "budget_dimensions"("fiscal_year_id", "currency_code", "path_id");

-- CreateIndex
CREATE UNIQUE INDEX "budget_dimensions_fiscal_year_id_path_id_currency_code_key" ON "budget_dimensions"("fiscal_year_id", "path_id", "currency_code");

-- CreateIndex
CREATE UNIQUE INDEX "data_sources_checksum_sha256_key" ON "data_sources"("checksum_sha256");

-- CreateIndex
CREATE INDEX "data_sources_source_system_source_name_idx" ON "data_sources"("source_system", "source_name");

-- CreateIndex
CREATE INDEX "budget_lines_dimension_id_status_idx" ON "budget_lines"("dimension_id", "status");

-- CreateIndex
CREATE INDEX "budget_revisions_budget_line_id_status_idx" ON "budget_revisions"("budget_line_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "budget_revisions_budget_line_id_sequence_key" ON "budget_revisions"("budget_line_id", "sequence");

-- CreateIndex
CREATE INDEX "opening_balance_records_dimension_id_status_idx" ON "opening_balance_records"("dimension_id", "status");

-- CreateIndex
CREATE INDEX "budget_reporting_scopes_dimension_id_active_idx" ON "budget_reporting_scopes"("dimension_id", "active");

-- CreateIndex
CREATE INDEX "realization_coverages_coverage_status_as_of_idx" ON "realization_coverages"("coverage_status", "as_of");

-- CreateIndex
CREATE INDEX "transactions_fiscal_year_id_transaction_date_status_currenc_idx" ON "transactions"("fiscal_year_id", "transaction_date", "status", "currency_code");

-- CreateIndex
CREATE INDEX "transactions_dimension_id_status_transaction_date_idx" ON "transactions"("dimension_id", "status", "transaction_date");

-- CreateIndex
CREATE UNIQUE INDEX "transactions_source_system_source_transaction_id_fiscal_yea_key" ON "transactions"("source_system", "source_transaction_id", "fiscal_year_id");

-- CreateIndex
CREATE INDEX "transaction_status_events_transaction_id_occurred_at_idx" ON "transaction_status_events"("transaction_id", "occurred_at");

-- CreateIndex
CREATE INDEX "realization_summaries_dimension_id_currency_code_as_of_idx" ON "realization_summaries"("dimension_id", "currency_code", "as_of");

-- CreateIndex
CREATE UNIQUE INDEX "summary_coverage_links_summary_id_coverage_id_source_row_key" ON "summary_coverage_links"("summary_id", "coverage_id", "source_row");

-- CreateIndex
CREATE INDEX "commitments_dimension_id_status_currency_code_idx" ON "commitments"("dimension_id", "status", "currency_code");

-- CreateIndex
CREATE INDEX "commitment_amount_adjustments_commitment_id_created_at_idx" ON "commitment_amount_adjustments"("commitment_id", "created_at");

-- CreateIndex
CREATE INDEX "commitment_status_events_commitment_id_occurred_at_idx" ON "commitment_status_events"("commitment_id", "occurred_at");

-- CreateIndex
CREATE INDEX "commitment_fulfillments_commitment_id_created_at_idx" ON "commitment_fulfillments"("commitment_id", "created_at");

-- CreateIndex
CREATE INDEX "import_batches_status_created_at_idx" ON "import_batches"("status", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "import_batches_checksum_sha256_profile_code_profile_version_key" ON "import_batches"("checksum_sha256", "profile_code", "profile_version");

-- CreateIndex
CREATE INDEX "import_rows_batch_id_validation_status_source_row_number_idx" ON "import_rows"("batch_id", "validation_status", "source_row_number");

-- CreateIndex
CREATE UNIQUE INDEX "import_rows_batch_id_source_row_number_key" ON "import_rows"("batch_id", "source_row_number");

-- CreateIndex
CREATE UNIQUE INDEX "import_rows_batch_id_snapshot_row_fingerprint_key" ON "import_rows"("batch_id", "snapshot_row_fingerprint");

-- CreateIndex
CREATE INDEX "import_row_targets_import_row_id_result_status_idx" ON "import_row_targets"("import_row_id", "result_status");

-- CreateIndex
CREATE INDEX "reconciliation_runs_status_created_at_idx" ON "reconciliation_runs"("status", "created_at");

-- CreateIndex
CREATE INDEX "reconciliation_matches_run_id_disposition_idx" ON "reconciliation_matches"("run_id", "disposition");

-- CreateIndex
CREATE INDEX "historical_migrations_decision_created_at_idx" ON "historical_migrations"("decision", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "document_versions_object_key_key" ON "document_versions"("object_key");

-- CreateIndex
CREATE INDEX "document_versions_document_id_scan_status_idx" ON "document_versions"("document_id", "scan_status");

-- CreateIndex
CREATE UNIQUE INDEX "document_versions_document_id_version_key" ON "document_versions"("document_id", "version");

-- CreateIndex
CREATE INDEX "document_access_events_document_id_occurred_at_idx" ON "document_access_events"("document_id", "occurred_at");

-- CreateIndex
CREATE INDEX "correction_requests_fiscal_year_id_status_idx" ON "correction_requests"("fiscal_year_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "correction_targets_correction_id_target_type_target_id_key" ON "correction_targets"("correction_id", "target_type", "target_id");

-- CreateIndex
CREATE INDEX "audit_events_entity_type_entity_id_occurred_at_idx" ON "audit_events"("entity_type", "entity_id", "occurred_at");

-- CreateIndex
CREATE INDEX "audit_events_actor_id_occurred_at_idx" ON "audit_events"("actor_id", "occurred_at");

-- AddForeignKey
ALTER TABLE "user_roles" ADD CONSTRAINT "user_roles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_roles" ADD CONSTRAINT "user_roles_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "roles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permissions" ADD CONSTRAINT "role_permissions_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "roles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permissions" ADD CONSTRAINT "role_permissions_permission_id_fkey" FOREIGN KEY ("permission_id") REFERENCES "permissions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "break_glass_requests" ADD CONSTRAINT "break_glass_requests_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "break_glass_requests" ADD CONSTRAINT "break_glass_requests_reviewer_id_fkey" FOREIGN KEY ("reviewer_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fiscal_periods" ADD CONSTRAINT "fiscal_periods_fiscal_year_id_fkey" FOREIGN KEY ("fiscal_year_id") REFERENCES "fiscal_years"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fiscal_budget_codes" ADD CONSTRAINT "fiscal_budget_codes_fiscal_year_id_fkey" FOREIGN KEY ("fiscal_year_id") REFERENCES "fiscal_years"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fiscal_budget_codes" ADD CONSTRAINT "fiscal_budget_codes_parent_id_fkey" FOREIGN KEY ("parent_id") REFERENCES "fiscal_budget_codes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_code_paths" ADD CONSTRAINT "budget_code_paths_fiscal_year_id_fkey" FOREIGN KEY ("fiscal_year_id") REFERENCES "fiscal_years"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_dimensions" ADD CONSTRAINT "budget_dimensions_fiscal_year_id_fkey" FOREIGN KEY ("fiscal_year_id") REFERENCES "fiscal_years"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_dimensions" ADD CONSTRAINT "budget_dimensions_path_id_fkey" FOREIGN KEY ("path_id") REFERENCES "budget_code_paths"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_dimensions" ADD CONSTRAINT "budget_dimensions_currency_code_fkey" FOREIGN KEY ("currency_code") REFERENCES "currencies"("code") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_lines" ADD CONSTRAINT "budget_lines_dimension_id_fkey" FOREIGN KEY ("dimension_id") REFERENCES "budget_dimensions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_lines" ADD CONSTRAINT "budget_lines_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "data_sources"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_revisions" ADD CONSTRAINT "budget_revisions_budget_line_id_fkey" FOREIGN KEY ("budget_line_id") REFERENCES "budget_lines"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_revisions" ADD CONSTRAINT "budget_revisions_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "data_sources"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "opening_balance_records" ADD CONSTRAINT "opening_balance_records_dimension_id_fkey" FOREIGN KEY ("dimension_id") REFERENCES "budget_dimensions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "opening_balance_records" ADD CONSTRAINT "opening_balance_records_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "data_sources"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_reporting_scopes" ADD CONSTRAINT "budget_reporting_scopes_dimension_id_fkey" FOREIGN KEY ("dimension_id") REFERENCES "budget_dimensions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "realization_coverages" ADD CONSTRAINT "realization_coverages_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "data_sources"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transactions" ADD CONSTRAINT "transactions_fiscal_year_id_fkey" FOREIGN KEY ("fiscal_year_id") REFERENCES "fiscal_years"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transactions" ADD CONSTRAINT "transactions_dimension_id_fkey" FOREIGN KEY ("dimension_id") REFERENCES "budget_dimensions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transactions" ADD CONSTRAINT "transactions_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "data_sources"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transactions" ADD CONSTRAINT "transactions_reversal_of_id_fkey" FOREIGN KEY ("reversal_of_id") REFERENCES "transactions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transaction_status_events" ADD CONSTRAINT "transaction_status_events_transaction_id_fkey" FOREIGN KEY ("transaction_id") REFERENCES "transactions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "realization_summaries" ADD CONSTRAINT "realization_summaries_coverage_id_fkey" FOREIGN KEY ("coverage_id") REFERENCES "realization_coverages"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "realization_summaries" ADD CONSTRAINT "realization_summaries_dimension_id_fkey" FOREIGN KEY ("dimension_id") REFERENCES "budget_dimensions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "realization_summaries" ADD CONSTRAINT "realization_summaries_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "data_sources"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "summary_coverage_links" ADD CONSTRAINT "summary_coverage_links_summary_id_fkey" FOREIGN KEY ("summary_id") REFERENCES "realization_summaries"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "summary_coverage_links" ADD CONSTRAINT "summary_coverage_links_coverage_id_fkey" FOREIGN KEY ("coverage_id") REFERENCES "realization_coverages"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "commitments" ADD CONSTRAINT "commitments_dimension_id_fkey" FOREIGN KEY ("dimension_id") REFERENCES "budget_dimensions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "commitments" ADD CONSTRAINT "commitments_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "data_sources"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "commitment_amount_adjustments" ADD CONSTRAINT "commitment_amount_adjustments_commitment_id_fkey" FOREIGN KEY ("commitment_id") REFERENCES "commitments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "commitment_status_events" ADD CONSTRAINT "commitment_status_events_commitment_id_fkey" FOREIGN KEY ("commitment_id") REFERENCES "commitments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "commitment_fulfillments" ADD CONSTRAINT "commitment_fulfillments_commitment_id_fkey" FOREIGN KEY ("commitment_id") REFERENCES "commitments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "commitment_fulfillments" ADD CONSTRAINT "commitment_fulfillments_transaction_id_fkey" FOREIGN KEY ("transaction_id") REFERENCES "transactions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "commitment_fulfillments" ADD CONSTRAINT "commitment_fulfillments_summary_id_fkey" FOREIGN KEY ("summary_id") REFERENCES "realization_summaries"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "import_batches" ADD CONSTRAINT "import_batches_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "data_sources"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "import_rows" ADD CONSTRAINT "import_rows_batch_id_fkey" FOREIGN KEY ("batch_id") REFERENCES "import_batches"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "import_row_targets" ADD CONSTRAINT "import_row_targets_import_row_id_fkey" FOREIGN KEY ("import_row_id") REFERENCES "import_rows"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reconciliation_runs" ADD CONSTRAINT "reconciliation_runs_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "data_sources"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reconciliation_runs" ADD CONSTRAINT "reconciliation_runs_import_batch_id_fkey" FOREIGN KEY ("import_batch_id") REFERENCES "import_batches"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reconciliation_matches" ADD CONSTRAINT "reconciliation_matches_run_id_fkey" FOREIGN KEY ("run_id") REFERENCES "reconciliation_runs"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reconciliation_matches" ADD CONSTRAINT "reconciliation_matches_transaction_id_fkey" FOREIGN KEY ("transaction_id") REFERENCES "transactions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reconciliation_matches" ADD CONSTRAINT "reconciliation_matches_summary_id_fkey" FOREIGN KEY ("summary_id") REFERENCES "realization_summaries"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "historical_migrations" ADD CONSTRAINT "historical_migrations_import_batch_id_fkey" FOREIGN KEY ("import_batch_id") REFERENCES "import_batches"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "historical_migrations" ADD CONSTRAINT "historical_migrations_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "data_sources"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "documents" ADD CONSTRAINT "documents_current_version_id_fkey" FOREIGN KEY ("current_version_id") REFERENCES "document_versions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "document_versions" ADD CONSTRAINT "document_versions_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "document_access_events" ADD CONSTRAINT "document_access_events_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "document_access_events" ADD CONSTRAINT "document_access_events_version_id_fkey" FOREIGN KEY ("version_id") REFERENCES "document_versions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transaction_documents" ADD CONSTRAINT "transaction_documents_transaction_id_fkey" FOREIGN KEY ("transaction_id") REFERENCES "transactions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transaction_documents" ADD CONSTRAINT "transaction_documents_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "commitment_documents" ADD CONSTRAINT "commitment_documents_commitment_id_fkey" FOREIGN KEY ("commitment_id") REFERENCES "commitments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "commitment_documents" ADD CONSTRAINT "commitment_documents_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_line_documents" ADD CONSTRAINT "budget_line_documents_budget_line_id_fkey" FOREIGN KEY ("budget_line_id") REFERENCES "budget_lines"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_line_documents" ADD CONSTRAINT "budget_line_documents_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_revision_documents" ADD CONSTRAINT "budget_revision_documents_revision_id_fkey" FOREIGN KEY ("revision_id") REFERENCES "budget_revisions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "budget_revision_documents" ADD CONSTRAINT "budget_revision_documents_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "import_documents" ADD CONSTRAINT "import_documents_import_batch_id_fkey" FOREIGN KEY ("import_batch_id") REFERENCES "import_batches"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "import_documents" ADD CONSTRAINT "import_documents_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fiscal_year_documents" ADD CONSTRAINT "fiscal_year_documents_fiscal_year_id_fkey" FOREIGN KEY ("fiscal_year_id") REFERENCES "fiscal_years"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fiscal_year_documents" ADD CONSTRAINT "fiscal_year_documents_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "correction_requests" ADD CONSTRAINT "correction_requests_fiscal_year_id_fkey" FOREIGN KEY ("fiscal_year_id") REFERENCES "fiscal_years"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "correction_requests" ADD CONSTRAINT "correction_requests_requester_id_fkey" FOREIGN KEY ("requester_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "correction_requests" ADD CONSTRAINT "correction_requests_authorizer_id_fkey" FOREIGN KEY ("authorizer_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "correction_requests" ADD CONSTRAINT "correction_requests_executor_id_fkey" FOREIGN KEY ("executor_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "correction_targets" ADD CONSTRAINT "correction_targets_correction_id_fkey" FOREIGN KEY ("correction_id") REFERENCES "correction_requests"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_events" ADD CONSTRAINT "audit_events_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_events" ADD CONSTRAINT "audit_events_correction_id_fkey" FOREIGN KEY ("correction_id") REFERENCES "correction_requests"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Foundation integrity functions and guards.
CREATE OR REPLACE FUNCTION fh_assert_fiscal_year_unlocked()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  fiscal_year_id uuid;
  fiscal_year_status text;
BEGIN
  fiscal_year_id := CASE WHEN TG_OP = 'DELETE' THEN OLD.fiscal_year_id ELSE NEW.fiscal_year_id END;
  SELECT status INTO fiscal_year_status FROM fiscal_years WHERE id = fiscal_year_id FOR UPDATE;
  IF fiscal_year_status = 'LOCKED'
     AND COALESCE(current_setting('finance_hub.correction_context', true), '') <> 'authorized' THEN
    RAISE EXCEPTION 'FISCAL_YEAR_LOCKED' USING ERRCODE = 'P0001';
  END IF;
  RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END;
$$;

CREATE OR REPLACE FUNCTION fh_assert_dimension_unlocked()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  dimension_id uuid;
  fiscal_year_status text;
BEGIN
  dimension_id := CASE WHEN TG_OP = 'DELETE' THEN OLD.dimension_id ELSE NEW.dimension_id END;
  SELECT fy.status
    INTO fiscal_year_status
    FROM budget_dimensions bd
    JOIN fiscal_years fy ON fy.id = bd.fiscal_year_id
   WHERE bd.id = dimension_id
   FOR UPDATE OF fy;
  IF fiscal_year_status = 'LOCKED'
     AND COALESCE(current_setting('finance_hub.correction_context', true), '') <> 'authorized' THEN
    RAISE EXCEPTION 'FISCAL_YEAR_LOCKED' USING ERRCODE = 'P0001';
  END IF;
  RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END;
$$;

CREATE OR REPLACE FUNCTION fh_assert_budget_line_unlocked()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  budget_line_id uuid;
  fiscal_year_status text;
BEGIN
  budget_line_id := CASE WHEN TG_OP = 'DELETE' THEN OLD.budget_line_id ELSE NEW.budget_line_id END;
  SELECT fy.status
    INTO fiscal_year_status
    FROM budget_lines bl
    JOIN budget_dimensions bd ON bd.id = bl.dimension_id
    JOIN fiscal_years fy ON fy.id = bd.fiscal_year_id
   WHERE bl.id = budget_line_id
   FOR UPDATE OF fy;
  IF fiscal_year_status = 'LOCKED'
     AND COALESCE(current_setting('finance_hub.correction_context', true), '') <> 'authorized' THEN
    RAISE EXCEPTION 'FISCAL_YEAR_LOCKED' USING ERRCODE = 'P0001';
  END IF;
  RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END;
$$;

CREATE OR REPLACE FUNCTION fh_assert_transaction_unlocked()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  transaction_id uuid;
  fiscal_year_status text;
BEGIN
  transaction_id := CASE WHEN TG_OP = 'DELETE' THEN OLD.transaction_id ELSE NEW.transaction_id END;
  SELECT fy.status
    INTO fiscal_year_status
    FROM transactions t
    JOIN fiscal_years fy ON fy.id = t.fiscal_year_id
   WHERE t.id = transaction_id
   FOR UPDATE OF fy;
  IF fiscal_year_status = 'LOCKED'
     AND COALESCE(current_setting('finance_hub.correction_context', true), '') <> 'authorized' THEN
    RAISE EXCEPTION 'FISCAL_YEAR_LOCKED' USING ERRCODE = 'P0001';
  END IF;
  RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END;
$$;

CREATE OR REPLACE FUNCTION fh_assert_commitment_unlocked()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  commitment_id uuid;
  fiscal_year_status text;
BEGIN
  commitment_id := CASE WHEN TG_OP = 'DELETE' THEN OLD.commitment_id ELSE NEW.commitment_id END;
  SELECT fy.status
    INTO fiscal_year_status
    FROM commitments c
    JOIN budget_dimensions bd ON bd.id = c.dimension_id
    JOIN fiscal_years fy ON fy.id = bd.fiscal_year_id
   WHERE c.id = commitment_id
   FOR UPDATE OF fy;
  IF fiscal_year_status = 'LOCKED'
     AND COALESCE(current_setting('finance_hub.correction_context', true), '') <> 'authorized' THEN
    RAISE EXCEPTION 'FISCAL_YEAR_LOCKED' USING ERRCODE = 'P0001';
  END IF;
  RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END;
$$;

CREATE OR REPLACE FUNCTION fh_assert_dimension_scope()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  expected_year uuid;
  expected_currency text;
BEGIN
  IF TG_TABLE_NAME = 'budget_dimensions' THEN
    SELECT fiscal_year_id INTO expected_year FROM budget_code_paths WHERE id = NEW.path_id;
    IF expected_year IS DISTINCT FROM NEW.fiscal_year_id THEN
      RAISE EXCEPTION 'BUDGET_PATH_FISCAL_YEAR_MISMATCH' USING ERRCODE = 'P0001';
    END IF;
  ELSE
    SELECT fiscal_year_id, currency_code
      INTO expected_year, expected_currency
      FROM budget_dimensions
     WHERE id = NEW.dimension_id;
    IF NEW.currency_code IS DISTINCT FROM expected_currency THEN
      RAISE EXCEPTION 'DIMENSION_SCOPE_MISMATCH' USING ERRCODE = 'P0001';
    END IF;
    IF TG_TABLE_NAME = 'transactions' AND NEW.fiscal_year_id IS DISTINCT FROM expected_year THEN
      RAISE EXCEPTION 'DIMENSION_SCOPE_MISMATCH' USING ERRCODE = 'P0001';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION fh_reject_append_only_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  RAISE EXCEPTION 'APPEND_ONLY_RECORD' USING ERRCODE = 'P0001';
END;
$$;

CREATE OR REPLACE FUNCTION fh_validate_period_scope()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  year_start date;
  year_end date;
BEGIN
  SELECT start_date, end_date INTO year_start, year_end FROM fiscal_years WHERE id = NEW.fiscal_year_id;
  IF NEW.start_date < year_start OR NEW.end_date > year_end OR NEW.start_date > NEW.end_date THEN
    RAISE EXCEPTION 'FISCAL_PERIOD_OUT_OF_SCOPE' USING ERRCODE = 'P0001';
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER budget_dimensions_lock_guard
  BEFORE INSERT OR UPDATE OR DELETE ON budget_dimensions
  FOR EACH ROW EXECUTE FUNCTION fh_assert_fiscal_year_unlocked();

CREATE TRIGGER transactions_lock_guard
  BEFORE INSERT OR UPDATE OR DELETE ON transactions
  FOR EACH ROW EXECUTE FUNCTION fh_assert_fiscal_year_unlocked();

CREATE TRIGGER reconciliation_runs_lock_guard
  BEFORE INSERT OR UPDATE OR DELETE ON reconciliation_runs
  FOR EACH ROW EXECUTE FUNCTION fh_assert_fiscal_year_unlocked();

CREATE TRIGGER budget_lines_lock_guard
  BEFORE INSERT OR UPDATE OR DELETE ON budget_lines
  FOR EACH ROW EXECUTE FUNCTION fh_assert_dimension_unlocked();

CREATE TRIGGER opening_balances_lock_guard
  BEFORE INSERT OR UPDATE OR DELETE ON opening_balance_records
  FOR EACH ROW EXECUTE FUNCTION fh_assert_dimension_unlocked();

CREATE TRIGGER realization_summaries_lock_guard
  BEFORE INSERT OR UPDATE OR DELETE ON realization_summaries
  FOR EACH ROW EXECUTE FUNCTION fh_assert_dimension_unlocked();

CREATE TRIGGER commitments_lock_guard
  BEFORE INSERT OR UPDATE OR DELETE ON commitments
  FOR EACH ROW EXECUTE FUNCTION fh_assert_dimension_unlocked();

CREATE TRIGGER budget_revisions_lock_guard
  BEFORE INSERT OR UPDATE OR DELETE ON budget_revisions
  FOR EACH ROW EXECUTE FUNCTION fh_assert_budget_line_unlocked();

CREATE TRIGGER transaction_events_lock_guard
  BEFORE INSERT OR UPDATE OR DELETE ON transaction_status_events
  FOR EACH ROW EXECUTE FUNCTION fh_assert_transaction_unlocked();

CREATE TRIGGER commitment_adjustments_lock_guard
  BEFORE INSERT OR UPDATE OR DELETE ON commitment_amount_adjustments
  FOR EACH ROW EXECUTE FUNCTION fh_assert_commitment_unlocked();

CREATE TRIGGER commitment_events_lock_guard
  BEFORE INSERT OR UPDATE OR DELETE ON commitment_status_events
  FOR EACH ROW EXECUTE FUNCTION fh_assert_commitment_unlocked();

CREATE TRIGGER commitment_fulfillments_lock_guard
  BEFORE INSERT OR UPDATE OR DELETE ON commitment_fulfillments
  FOR EACH ROW EXECUTE FUNCTION fh_assert_commitment_unlocked();

CREATE TRIGGER budget_dimension_scope_guard
  BEFORE INSERT OR UPDATE ON budget_dimensions
  FOR EACH ROW EXECUTE FUNCTION fh_assert_dimension_scope();

CREATE TRIGGER transaction_dimension_scope_guard
  BEFORE INSERT OR UPDATE ON transactions
  FOR EACH ROW EXECUTE FUNCTION fh_assert_dimension_scope();

CREATE TRIGGER commitment_dimension_scope_guard
  BEFORE INSERT OR UPDATE ON commitments
  FOR EACH ROW EXECUTE FUNCTION fh_assert_dimension_scope();

CREATE TRIGGER summary_dimension_scope_guard
  BEFORE INSERT OR UPDATE ON realization_summaries
  FOR EACH ROW EXECUTE FUNCTION fh_assert_dimension_scope();

CREATE TRIGGER fiscal_period_scope_guard
  BEFORE INSERT OR UPDATE ON fiscal_periods
  FOR EACH ROW EXECUTE FUNCTION fh_validate_period_scope();

ALTER TABLE transactions
  ADD CONSTRAINT transactions_amount_scale_ck CHECK (amount = round(amount, 6)),
  ADD CONSTRAINT transactions_kind_ck CHECK (transaction_kind IN ('REALIZATION', 'REVERSAL'));

ALTER TABLE commitments
  ADD CONSTRAINT commitments_initial_amount_ck CHECK (initial_amount >= 0 AND initial_amount = round(initial_amount, 6));

ALTER TABLE commitment_amount_adjustments
  ADD CONSTRAINT commitment_adjustments_amount_scale_ck
    CHECK (before_amount = round(before_amount, 6) AND delta = round(delta, 6) AND after_amount = round(after_amount, 6));

ALTER TABLE commitment_fulfillments
  ADD CONSTRAINT commitment_fulfillments_amount_ck CHECK (amount >= 0 AND amount = round(amount, 6)),
  ADD CONSTRAINT commitment_fulfillments_one_target_ck CHECK (
    (transaction_id IS NOT NULL)::int + (summary_id IS NOT NULL)::int = 1
  );

CREATE UNIQUE INDEX budget_lines_one_active_per_dimension_idx
  ON budget_lines (dimension_id)
  WHERE status = 'ACTIVE';

CREATE OR REPLACE FUNCTION fh_reject_append_only_update_delete()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  RAISE EXCEPTION 'APPEND_ONLY_RECORD' USING ERRCODE = 'P0001';
END;
$$;

CREATE TRIGGER data_sources_append_only_guard
  BEFORE UPDATE OR DELETE ON data_sources
  FOR EACH ROW EXECUTE FUNCTION fh_reject_append_only_update_delete();

CREATE TRIGGER budget_revisions_append_only_guard
  BEFORE UPDATE OR DELETE ON budget_revisions
  FOR EACH ROW EXECUTE FUNCTION fh_reject_append_only_update_delete();

CREATE TRIGGER transaction_events_append_only_guard
  BEFORE UPDATE OR DELETE ON transaction_status_events
  FOR EACH ROW EXECUTE FUNCTION fh_reject_append_only_update_delete();

CREATE TRIGGER commitment_events_append_only_guard
  BEFORE UPDATE OR DELETE ON commitment_status_events
  FOR EACH ROW EXECUTE FUNCTION fh_reject_append_only_update_delete();

CREATE TRIGGER document_versions_append_only_guard
  BEFORE UPDATE OR DELETE ON document_versions
  FOR EACH ROW EXECUTE FUNCTION fh_reject_append_only_update_delete();

CREATE TRIGGER audit_events_append_only_guard
  BEFORE UPDATE OR DELETE ON audit_events
  FOR EACH ROW EXECUTE FUNCTION fh_reject_append_only_update_delete();

CREATE VIEW budget_monitoring_v AS
SELECT
  bd.id AS budget_dimension_id,
  bd.fiscal_year_id,
  bd.currency_code,
  bl.initial_amount AS initial_pagu,
  COALESCE((
    SELECT SUM(br.delta)
    FROM budget_revisions br
    WHERE br.budget_line_id = bl.id AND br.status = 'APPROVED'
  ), 0)::numeric(24, 6) AS approved_revision_delta,
  COALESCE((
    SELECT SUM(t.amount)
    FROM transactions t
    WHERE t.dimension_id = bd.id AND t.status = 'VERIFIED'
  ), 0)::numeric(24, 6) AS verified_realization,
  now() AS last_calculated_at
FROM budget_dimensions bd
LEFT JOIN budget_lines bl
  ON bl.dimension_id = bd.id AND bl.status = 'ACTIVE';
