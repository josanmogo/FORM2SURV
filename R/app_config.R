read_product_config <- function(base_dir = ".") {
  path <- file.path(base_dir, "config", "product.yml")
  defaults <- list(
    app_name = "FORM2SURV",
    app_version = "3.0.0",
    release_date = "2026-07-03",
    prompt_version = "V2",
    schema_version = "FORM2SURV-CRF-V2-1.0",
    template_name = "Mexico City COVID-19 CRF - thesis V2",
    validation_status = "Internally evaluated extraction configuration; deployed application pending end-to-end validation",
    intended_use = "Controlled demonstration and supervised first-pass digitisation using synthetic or appropriately de-identified CRFs.",
    prohibited_use = "Autonomous entry into official surveillance databases or use with identifiable data in an unauthorised environment.",
    author = "José Montes",
    affiliation = "Tsinghua University, Vanke School of Public Health",
    contact = "josea_montes@hotmail.com",
    repository_url = "Not yet published"
  )
  if (!file.exists(path)) return(defaults)
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  lines <- lines[nzchar(trimws(lines)) & !grepl("^\\s*#", lines)]
  parsed <- lapply(lines, function(line) {
    parts <- strsplit(line, ":", fixed = TRUE)[[1]]
    if (length(parts) < 2) return(NULL)
    key <- trimws(parts[[1]])
    value <- trimws(paste(parts[-1], collapse = ":"))
    value <- sub("^['\"]|['\"]$", "", value)
    stats::setNames(list(value), key)
  })
  utils::modifyList(defaults, do.call(c, parsed[!vapply(parsed, is.null, logical(1))]))
}

product_config <- function() read_product_config(".")

app_version <- function() product_config()$app_version

schema_version <- function() product_config()$schema_version

template_name <- function() product_config()$template_name

prompt_version <- function() product_config()$prompt_version

crf_fields <- function() {
  c(
    "sex", "dob_yyyy", "dob_mm", "dob_dd", "indigenous_group",
    "symptom_onset_date", "admission_date", "notification_date",
    "sample_taken", "sample_result", "diabetes", "hypertension",
    "probable_diagnosis", "evolution", "icu_admission"
  )
}

bool_fields <- function() {
  c("indigenous_group", "sample_taken", "diabetes", "hypertension", "icu_admission")
}

date_fields <- function() {
  c("symptom_onset_date", "admission_date", "notification_date")
}

priority_fields <- function() {
  c("dob_yyyy", "dob_mm", "dob_dd", "symptom_onset_date", "admission_date", "notification_date", "evolution")
}

app_config <- function() {
  list(
    api_key = Sys.getenv("OPENAI_API_KEY", unset = ""),
    model = Sys.getenv("OPENAI_MODEL", unset = "gpt-5.4-mini"),
    max_file_mb = as.numeric(Sys.getenv("FORM2SURV_MAX_FILE_MB", unset = "20")),
    max_total_mb = as.numeric(Sys.getenv("FORM2SURV_MAX_TOTAL_MB", unset = "80")),
    pdf_dpi = as.integer(Sys.getenv("FORM2SURV_PDF_DPI", unset = "300")),
    timeout = as.numeric(Sys.getenv("FORM2SURV_REQUEST_TIMEOUT", unset = "120")),
    max_retries = as.integer(Sys.getenv("FORM2SURV_MAX_RETRIES", unset = "3")),
    allow_store = identical(tolower(Sys.getenv("FORM2SURV_OPENAI_STORE", unset = "false")), "true")
  )
}

safe_record_id <- function(x) {
  x <- trimws(as.character(x %||% ""))
  x <- gsub("[^A-Za-z0-9._-]+", "_", x)
  x <- gsub("^_+|_+$", "", x)
  x
}

`%||%` <- function(x, y) {
  if (is.null(x) || length(x) == 0) return(y)
  if (is.atomic(x) && length(x) == 1 && (is.na(x) || identical(x, ""))) return(y)
  x
}

prompt_paths <- function(base_dir = ".") {
  list(
    v2 = file.path(base_dir, "prompts", "v2_prompt.txt"),
    required = file.path(base_dir, "prompts", "V2_PROMPT_REQUIRED.txt"),
    page_context = file.path(base_dir, "prompts", "page_context.txt")
  )
}

read_required_prompt <- function(base_dir = ".") {
  paths <- prompt_paths(base_dir)
  if (!file.exists(paths$v2) || file.info(paths$v2)$size < 1000) {
    msg <- paste(
      "Exact thesis Prompt V2 is required before FORM2SURV can start.",
      "Copy Appendix B Prompt V2 into prompts/v2_prompt.txt.",
      sep = "\n"
    )
    dir.create(dirname(paths$required), recursive = TRUE, showWarnings = FALSE)
    writeLines(msg, paths$required)
    stop(msg, call. = FALSE)
  }
  paste(readLines(paths$v2, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
}

read_page_context <- function(page_number, total_pages, base_dir = ".") {
  path <- prompt_paths(base_dir)$page_context
  txt <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  txt <- gsub("\\{PAGE_NUMBER\\}", page_number, txt)
  txt <- gsub("\\{TOTAL_PAGES\\}", total_pages, txt)
  txt
}

prompt_checksum <- function(base_dir = ".") {
  if (!requireNamespace("digest", quietly = TRUE)) return(NA_character_)
  digest::digest(read_required_prompt(base_dir), algo = "sha256")
}

api_status <- function() {
  if (nzchar(app_config()$api_key)) "API configured" else "API not configured"
}
