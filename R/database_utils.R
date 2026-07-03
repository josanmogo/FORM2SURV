record_to_row <- function(record_id, record) {
  if (!is.null(record$record) && !is.null(record$form2surv_approval)) record <- record$record
  values <- lapply(crf_fields(), function(nm) {
    val <- record[[nm]]
    if (is.null(val)) "" else as.character(val)
  })
  names(values) <- crf_fields()
  tibble::as_tibble(c(list(record_id = record_id), values), .name_repair = "minimal")
}

parse_json_file <- function(path) {
  txt <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  parsed <- tryCatch(jsonlite::fromJSON(txt, simplifyVector = FALSE), error = identity)
  if (inherits(parsed, "error")) return(list(valid = FALSE, error = parsed$message, record = NULL))
  if (is.null(parsed$form2surv_approval) || !isTRUE(parsed$form2surv_approval$approved)) {
    return(list(valid = FALSE, error = "JSON file is not an approved FORM2SURV record.", record = NULL))
  }
  if (!identical(parsed$form2surv_approval$schema_version, schema_version())) {
    return(list(valid = FALSE, error = "Incompatible schema version. Harmonisation is required before consolidation.", record = NULL))
  }
  val <- validate_crf_record(parsed$record)
  if (!val$valid) return(list(valid = FALSE, error = paste(val$errors, collapse = "; "), record = NULL))
  list(valid = TRUE, error = "", record = parsed)
}

build_database <- function(records) {
  rows <- purrr::imap(records, ~ record_to_row(.y, .x))
  dplyr::bind_rows(rows)[, c("record_id", crf_fields())]
}

read_existing_jsons <- function(files) {
  if (is.null(files) || nrow(files) == 0) return(list(valid = list(), invalid = tibble::tibble(filename = character(), reason = character())))
  valid <- list()
  invalid <- tibble::tibble(filename = character(), reason = character())
  for (i in seq_len(nrow(files))) {
    id <- safe_record_id(tools::file_path_sans_ext(files$name[i]))
    res <- parse_json_file(files$datapath[i])
    if (res$valid) valid[[id]] <- res$record else invalid <- dplyr::bind_rows(invalid, tibble::tibble(filename = files$name[i], reason = res$error))
  }
  list(valid = valid, invalid = invalid)
}
