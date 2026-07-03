new_session_dir <- function() {
  path <- file.path(tempdir(), paste0("form2surv_", paste(sample(c(letters, 0:9), 16, TRUE), collapse = "")))
  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  path
}

cleanup_session_dir <- function(path) {
  if (!is.null(path) && nzchar(path) && dir.exists(path)) unlink(path, recursive = TRUE, force = TRUE)
}
