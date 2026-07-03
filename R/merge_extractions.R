merge_field_values <- function(values, page_status = rep("valid", length(values))) {
  if (any(page_status != "valid")) {
    return(list(value = NULL, status = "Blocked - page failed or invalid", conflict = TRUE))
  }
  non_null <- values[!vapply(values, is.null, logical(1))]
  if (length(non_null) == 0) return(list(value = NULL, status = "All pages null", conflict = FALSE))
  keys <- vapply(non_null, function(x) jsonlite::toJSON(x, auto_unbox = TRUE, null = "null"), character(1))
  unique_keys <- unique(keys)
  if (length(unique_keys) == 1) {
    return(list(value = non_null[[1]], status = "Merged", conflict = FALSE))
  }
  list(value = NULL, status = "Conflict - human review required", conflict = TRUE)
}

merge_page_extractions <- function(page_records, page_status = rep("valid", length(page_records))) {
  fields <- crf_fields()
  merged <- empty_crf_record()
  field_status <- list()
  page_values <- list()
  for (field in fields) {
    vals <- lapply(page_records, function(x) x[[field]])
    res <- merge_field_values(vals, page_status)
    merged[[field]] <- res$value
    field_status[[field]] <- list(status = res$status, conflict = res$conflict)
    page_values[[field]] <- vals
  }
  list(
    final = merged,
    field_status = field_status,
    page_values = page_values,
    can_finalize = all(page_status == "valid")
  )
}
