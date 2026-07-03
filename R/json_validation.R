is_nullish <- function(x) is.null(x) || length(x) == 0 || identical(x, NA)

empty_crf_record <- function() {
  stats::setNames(rep(list(NULL), length(crf_fields())), crf_fields())
}

validate_crf_record <- function(x) {
  if (is.character(x) && length(x) == 1) {
    parsed <- tryCatch(jsonlite::fromJSON(x, simplifyVector = FALSE), error = identity)
    if (inherits(parsed, "error")) return(list(valid = FALSE, errors = paste("Malformed JSON:", parsed$message)))
    x <- parsed
  }
  errors <- character()
  if (!is.list(x) || is.null(names(x))) {
    return(list(valid = FALSE, errors = "Record must be a named JSON object."))
  }
  fields <- crf_fields()
  missing <- setdiff(fields, names(x))
  extra <- setdiff(names(x), fields)
  if (length(missing)) errors <- c(errors, paste("Missing keys:", paste(missing, collapse = ", ")))
  if (length(extra)) errors <- c(errors, paste("Unexpected keys:", paste(extra, collapse = ", ")))
  for (nm in intersect(fields, names(x))) {
    val <- x[[nm]]
    if (is.null(val)) next
    if (nm == "sex" && !(is.character(val) && length(val) == 1 && val %in% c("Mujer", "Hombre"))) {
      errors <- c(errors, "sex must be Mujer, Hombre, or null.")
    }
    if (nm == "dob_yyyy" && !(is.character(val) && grepl("^[0-9]{4}$", val))) errors <- c(errors, "dob_yyyy must be a four-digit string or null.")
    if (nm == "dob_mm" && !(is.character(val) && grepl("^(0[1-9]|1[0-2])$", val))) errors <- c(errors, "dob_mm must be 01-12 or null.")
    if (nm == "dob_dd" && !(is.character(val) && grepl("^(0[1-9]|[12][0-9]|3[01])$", val))) errors <- c(errors, "dob_dd must be 01-31 or null.")
    if (nm %in% date_fields()) {
      parsed_date <- tryCatch(as.Date(val), error = function(e) NA)
      if (!(is.character(val) && grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", val) && !is.na(parsed_date))) {
      errors <- c(errors, paste(nm, "must be YYYY-MM-DD or null."))
      }
    }
    if (nm %in% bool_fields() && !is.logical(val)) errors <- c(errors, paste(nm, "must be true, false, or null."))
    if (nm %in% c("sample_result", "probable_diagnosis") && !is.character(val)) errors <- c(errors, paste(nm, "must be a string or null."))
    if (nm == "evolution" && !(is.numeric(val) && length(val) == 1 && val == as.integer(val))) errors <- c(errors, "evolution must be an integer or null.")
  }
  list(valid = length(errors) == 0, errors = errors)
}

normalise_json_record <- function(x) {
  fields <- crf_fields()
  out <- empty_crf_record()
  for (nm in fields) {
    out[[nm]] <- if (nm %in% names(x)) x[[nm]] else NULL
  }
  out
}

json_to_pretty <- function(x) {
  jsonlite::toJSON(x, auto_unbox = TRUE, pretty = TRUE, null = "null", na = "null")
}
