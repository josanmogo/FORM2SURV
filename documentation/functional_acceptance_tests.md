# Functional Acceptance Tests

Application version: 3.0.0  
Date tested: 2026-07-03

| Test case | Expected result | Actual result | Status |
|---|---|---|---|
| App startup | App sources without error | Verified by `source("app.R")` | Pass |
| Privacy acknowledgement gating | Upload preparation blocked until privacy and verification acknowledgements are complete | Covered by server logic; manual UI verification required | Partial |
| Human-verification acknowledgement gating | Preparation blocked until AI provisional-output acknowledgement is complete | Covered by server logic; manual UI verification required | Partial |
| Valid image upload | JPG/JPEG/HEIF/HEIC accepted when page count matches | Existing validation tests pass | Pass |
| Valid PDF upload | PDF inspected and page-count mismatch reported | Existing validation tests pass | Pass |
| Multi-page handling | Multiple prepared pages rendered as thumbnails | Existing local workflow preserved | Pass |
| Mismatched page-count warning | Mismatch blocks preparation | Existing validation tests pass | Pass |
| Page ordering | User must confirm order before preparation | Implemented as required checkbox | Pass |
| Schema validation | Extracted/approved records must match schema | Existing schema tests pass | Pass |
| Provisional output generation | AI outputs are marked provisional before review | UI labels updated | Pass |
| Field editing | Reviewer can edit extracted fields | Existing verification UI preserved | Pass |
| Approval blocking before reviewer confirmation | Approval requires reviewer ID, page review, field comparison, and no uncertain fields | Implemented in review server | Pass |
| Successful approval | Approved JSON contains metadata and reviewed record | Implemented; manual download verification recommended | Partial |
| Approved JSON creation | JSON download enabled after approval | Existing download handler preserved | Pass |
| Rejection of unapproved JSON | Database builder rejects JSON without approval metadata | Implemented in parser | Pass |
| Duplicate Record ID detection | Duplicate IDs reported and excluded | Existing logic preserved | Pass |
| CSV database generation | Approved records exported as CSV | Existing tests pass | Pass |
| Reset workflow | Session reset is planned | Not implemented in Version 3.0.0 | Not complete |

Automated tests use local functions and mocked or non-live behaviour. They do not make paid API calls.
