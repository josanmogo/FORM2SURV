# FORM2SURV reproducibility note

Release identity: FORM2SURV 3.0.0

FORM2SURV is reproducible as a versioned software workflow and documentation package. Exact live extraction outputs may not be fully reproducible because they depend on a hosted multimodal model whose behaviour and availability may change over time.

## Requirements

- R 4.5.2 was used for the capstone release.
- Shiny 1.14.0 was used for the deployed application.
- Restore dependencies from `renv.lock` when possible.
- Configure secrets through environment variables or deployment secrets. Do not commit `.Renviron`.

## Local launch

1. Copy `environment_variables.example` to `.Renviron`.
2. Add an authorised API key.
3. Run `Rscript run_local.R` or open the folder in RStudio and run the app.

## Tests

Run:

```r
setwd("FORM2SURV")
testthat::test_dir("tests/testthat")
```

Automated tests use local or mocked behaviour and do not make live paid API calls.

## Boundary of reproducibility

The 200-form extraction evaluation used the hosted ChatGPT web interface. The Shiny application is an API-based operationalisation of the final workflow and requires separate end-to-end validation.
