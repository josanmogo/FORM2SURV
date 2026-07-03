# FORM2SURV

**FORM2SURV: An AI-Assisted Paper-to-Digital Toolkit for Case-Based Public Health Surveillance**

FORM2SURV is a human-supervised toolkit that converts images or PDF files of paper public health surveillance case report forms into provisional structured records. Each extracted record must be verified and approved by a human reviewer before it is exported or included in a database.

FORM2SURV is designed to reduce the paper-to-digital bottleneck in hybrid case-based surveillance systems while preserving human accountability for final data quality.

FORM2SURV is a supervised first-pass digitisation toolkit. It does not support autonomous incorporation of AI-generated values into official surveillance systems.

Deployed demonstration application: https://josanmogo-form2surv.share.connect.posit.cloud/

Source-code repository: https://github.com/josanmogo/FORM2SURV

## Public-Health Problem

Hybrid surveillance programmes often continue to rely on handwritten or scanned case report forms. Manual transcription can delay availability of line-list data and increase repetitive workload. FORM2SURV demonstrates a supervised workflow for turning CRF images into structured JSON and a consolidated CSV database while keeping final review in human hands.

## Workflow

Paper CRF -> Image or PDF capture -> AI-assisted extraction -> Human verification -> Approved JSON -> Consolidated CSV

## Supported Inputs

- Saved image files: JPG, JPEG, HEIF, HEIC.
- One PDF containing the declared number of CRF pages.
- Direct phone-camera capture where supported by the browser.

## Outputs

- Provisional page-level structured JSON.
- Human-approved JSON record with approval metadata.
- Consolidated CSV database built from approved records only.

## Human-Verification Model

All AI-generated values are provisional. A human reviewer must compare extracted fields with the source CRF, correct values when needed, resolve uncertain fields, and approve the record before export.

## Version Information

Product metadata is stored in `config/product.yml`.

- Application version: 3.0.0
- Prompt configuration: V2
- Schema version: FORM2SURV-CRF-V2-1.0
- Release date: 2026-07-03
- Validation status: internally evaluated extraction configuration; deployed application pending end-to-end and external validation.
- Repository: https://github.com/josanmogo/FORM2SURV
- Release archive: `FORM2SURV_capstone_release_v3.0.0.zip`

## Installation

```r
install.packages("renv")
renv::restore()
```

If the lockfile is not fully materialised for your platform, install the packages in `DESCRIPTION`.

## API Configuration

Copy `.Renviron.example` to `.Renviron` for local development:

```text
OPENAI_API_KEY=replace_with_your_project_api_key
OPENAI_MODEL=gpt-5.4-mini
FORM2SURV_MAX_FILE_MB=20
FORM2SURV_MAX_TOTAL_MB=80
FORM2SURV_PDF_DPI=300
FORM2SURV_REQUEST_TIMEOUT=120
FORM2SURV_MAX_RETRIES=3
```

Do not commit or deploy `.Renviron`. For Posit Connect Cloud, deploy with secure environment variables:

```r
rsconnect::deployApp(
  appDir = "/path/to/FORM2SURV",
  envVars = c("OPENAI_API_KEY", "OPENAI_MODEL")
)
```

## Launch

```r
shiny::runApp()
```

## Demonstration Mode

Version 3.0.0 improves tutorial guidance but does not yet include a complete bundled offline demonstration record. This is listed as a known limitation and planned improvement.

<<<<<<< HEAD
## Screenshots

Application screenshots used in the capstone documentation are stored in `www/` as tutorial images.

=======
>>>>>>> 6a157cc64d7a15571601bfed8c0754b54075403c
## Privacy Warning

The public demonstration environment is not authorised for identifiable patient or surveillance data. Use only synthetic or appropriately de-identified forms unless you are authorised to use the configured institutional environment.

## Limitations

See `documentation/known_limitations.md`.

## Tests

```r
testthat::test_dir("tests/testthat")
```

Tests mock or inspect local functions and do not make paid API requests.

## Citation

FORM2SURV was developed by José Montes as part of a capstone project for obtaining the MPH degree at Tsinghua University, Vanke School of Public Health.
