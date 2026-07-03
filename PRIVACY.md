# FORM2SURV Privacy and Governance Notes

FORM2SURV is a supervised toolkit for demonstration and institutionally governed workflows. It does not establish HIPAA, GDPR, WHO, PAHO, or other regulatory compliance.

## What leaves the Shiny server

When extraction is run, each prepared page image is transmitted to the configured OpenAI API endpoint together with the extraction prompt and strict JSON schema. The PDF itself is not sent; PDFs are rendered locally into page images first.

## What is retained locally

During an active Shiny session, FORM2SURV stores temporary uploads, rendered page images, page-level JSON outputs, deterministic merge results, and audit metadata in a session-specific temporary directory.

Approved downloads may contain final JSON values or database CSV outputs. Source images are not exported by the application.

## What is deleted

Temporary page images and unapproved working files are deleted when the Shiny session ends where practical. FORM2SURV does not create a permanent server-side archive by default.

## Demonstration versus institutional deployment

For demonstrations, use synthetic or appropriately de-identified forms. Identifiable health data should not be processed unless the deployment environment is lawful, secure, institutionally approved, and configured under the appropriate data-governance arrangements.

## Human verification

AI output is provisional. A human reviewer must compare extracted values against the source CRF before a record is approved for surveillance use.
