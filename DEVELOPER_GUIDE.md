# FORM2SURV Developer Guide

## Architecture

```mermaid
flowchart TD
  A[Upload JPG/PDF] --> B[Validate pages]
  B --> C[Render or prepare page images]
  C --> D[Page-level API extraction]
  D --> E[Strict JSON validation]
  E --> F[Deterministic CRF merge]
  F --> G[Human verification]
  G --> H[Approved JSON]
  H --> I[Combined surveillance CSV]
```

## Modules

- `mod_home`: acknowledgement, privacy notice, API status, connection test.
- `mod_upload`: Record ID, page count, JPG/PDF upload, page preparation, previews.
- `mod_extraction`: sequential page-level API calls and page-level output display.
- `mod_review`: deterministic merge review, field editing, approval, downloads.
- `mod_database`: import approved JSON files and export row-based CSV.

## API request construction

`R/openai_client.R` calls the OpenAI Responses API using `httr2`. The API key is read server-side from `OPENAI_API_KEY`. Requests use the unchanged V2 prompt, the separate page-context message, one `input_image`, strict JSON schema output, and `store = false` unless explicitly overridden by an institutional deployment.

## Schema enforcement

`R/json_validation.R` validates all outputs locally after receipt. All 15 thesis fields are required. Additional keys are rejected. Null values are allowed.

## Merge logic

`R/merge_extractions.R` implements deterministic merge rules. Conflicting non-null values become `null` and are flagged for human review. Failed pages block finalisation.

## Approval workflow

The reviewer must provide an identifier and confirm comparison against the source CRF. The strict final JSON contains only schema fields. Audit JSON contains reviewer details, manual edits, page-level outputs, model, prompt checksum, and source image digests.

## Changing the CRF schema

Update `crf_fields()`, `crf_schema()`, `validate_crf_record()`, tests, and the prompt. Keep audit metadata separate from the strict extraction JSON.

## Replacing Prompt V2

Replace `prompts/v2_prompt.txt` with the exact Appendix B prompt. Do not modify `prompts/page_context.txt` unless the page orchestration design changes.

## Adding templates

Future template support should introduce template-specific schema, prompt, field controls, and merge rules without changing the existing Mexico City COVID-19 CRF template contract.
