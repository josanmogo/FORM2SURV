# Development note

FORM2SURV was built as a supervised human-in-the-loop Shiny toolkit. The implementation separates API integration, image/PDF preparation, JSON validation, deterministic merge rules, human verification, and database export.

The exact Appendix B Prompt V2 was located in `FINAL_CAPSTONE/MPH_CAPSTONE_JAMG_0630.docx` and extracted into `prompts/v2_prompt.txt`. The page-by-page orchestration text is stored separately in `prompts/page_context.txt` so the thesis prompt remains auditable.

Local package availability in this workspace is incomplete; several required packages, including `shiny`, `httr2`, `testthat`, `pdftools`, `magick`, `DT`, and `jsonvalidate`, were not installed at build time. Use `renv::restore()` before launching or running tests.
