validate_jpeg_files <- function(files, declared_pages, config = app_config()) {
  errors <- character()
  if (is.null(files) || nrow(files) == 0) errors <- c(errors, "No JPEG pages uploaded.")
  if (!is.null(files) && nrow(files) != declared_pages) errors <- c(errors, sprintf("Expected %s pages, received %s.", declared_pages, nrow(files)))
  if (!is.null(files) && nrow(files) > 0) {
    ext <- tolower(tools::file_ext(files$name))
    allowed_ext <- c("jpg", "jpeg", "heif", "heic")
    if (any(!ext %in% allowed_ext)) errors <- c(errors, "Only .jpg, .jpeg, .heif, and .heic files are accepted in image mode.")
    if (any(duplicated(files$name))) errors <- c(errors, "Duplicate file names detected. Remove or rename duplicate pages before preparation.")
    sizes <- file.info(files$datapath)$size
    if (any(is.na(sizes) | sizes <= 0)) errors <- c(errors, "One or more uploaded files are empty or unreadable.")
    if (any(sizes > config$max_file_mb * 1024^2)) errors <- c(errors, sprintf("One or more files exceed %.1f MB.", config$max_file_mb))
    if (sum(sizes, na.rm = TRUE) > config$max_total_mb * 1024^2) errors <- c(errors, sprintf("Total upload exceeds %.1f MB.", config$max_total_mb))
  }
  list(valid = length(errors) == 0, errors = errors)
}

image_quality_summary <- function(path) {
  size_kb <- round(file.info(path)$size / 1024, 1)
  if (!requireNamespace("magick", quietly = TRUE)) {
    return(list(width = NA_integer_, height = NA_integer_, size_kb = size_kb, warnings = "Image quality metrics unavailable because magick is not installed."))
  }
  info <- tryCatch(magick::image_info(magick::image_read(path)), error = identity)
  if (inherits(info, "error")) {
    return(list(width = NA_integer_, height = NA_integer_, size_kb = size_kb, warnings = paste("Image cannot be inspected:", info$message)))
  }
  ratio <- round(info$width / info$height, 2)
  warnings <- character()
  if (info$width < 900 || info$height < 900) warnings <- c(warnings, "Low dimensions; verify legibility.")
  if (size_kb < 80) warnings <- c(warnings, "Small file size; verify focus and compression quality.")
  if (ratio < 0.45 || ratio > 1.6) warnings <- c(warnings, "Unusual aspect ratio; verify full page and orientation.")
  list(width = info$width, height = info$height, size_kb = size_kb, warnings = paste(warnings, collapse = " "))
}

prepare_image <- function(path, out_dir, page_number) {
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  out <- file.path(out_dir, sprintf("page_%03d.jpg", page_number))
  if (requireNamespace("magick", quietly = TRUE)) {
    img <- magick::image_read(path)
    img <- tryCatch(
      {
        if ("image_auto_orient" %in% getNamespaceExports("magick")) {
          getExportedValue("magick", "image_auto_orient")(img)
        } else if ("image_orient" %in% getNamespaceExports("magick")) {
          magick::image_orient(img)
        } else {
          img
        }
      },
      error = function(e) img
    )
    img <- magick::image_convert(img, colorspace = "sRGB", format = "jpeg")
    info <- magick::image_info(img)
    if (max(info$width, info$height) > 3200) img <- magick::image_resize(img, "3200x3200>")
    magick::image_write(img, out, format = "jpeg", quality = 92)
  } else {
    file.copy(path, out, overwrite = TRUE)
  }
  out
}

image_digest <- function(path) digest::digest(file = path, algo = "sha256")

image_to_data_url <- function(path) {
  paste0("data:image/jpeg;base64,", base64enc::base64encode(path))
}
