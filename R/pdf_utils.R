validate_pdf_file <- function(file, declared_pages, config = app_config()) {
  errors <- character()
  if (is.null(file) || nrow(file) != 1) return(list(valid = FALSE, errors = "Upload exactly one PDF."))
  if (tolower(tools::file_ext(file$name)) != "pdf") errors <- c(errors, "The uploaded file must be a PDF.")
  size <- file.info(file$datapath)$size
  if (is.na(size) || size <= 0) errors <- c(errors, "PDF is empty or unreadable.")
  if (size > config$max_total_mb * 1024^2) errors <- c(errors, sprintf("PDF exceeds %.1f MB.", config$max_total_mb))
  if (!requireNamespace("pdftools", quietly = TRUE)) errors <- c(errors, "Package 'pdftools' is required for PDF mode.")
  page_count <- NA_integer_
  if (length(errors) == 0) {
    info <- tryCatch(pdftools::pdf_info(file$datapath), error = identity)
    if (inherits(info, "error")) errors <- c(errors, paste("PDF cannot be inspected:", info$message)) else page_count <- info$pages
    if (!is.na(page_count) && page_count != declared_pages) errors <- c(errors, sprintf("Declared %s pages but PDF contains %s pages.", declared_pages, page_count))
  }
  list(valid = length(errors) == 0, errors = errors, page_count = page_count)
}

render_pdf_pages <- function(pdf_path, out_dir, dpi = app_config()$pdf_dpi) {
  if (!requireNamespace("pdftools", quietly = TRUE)) stop("Package 'pdftools' is required for PDF rendering.", call. = FALSE)
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  pdftools::pdf_convert(pdf_path, format = "jpeg", dpi = dpi, filenames = file.path(out_dir, "page_%03d.jpg"))
}
