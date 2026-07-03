openai_headers <- function(api_key = app_config()$api_key) {
  if (!nzchar(api_key)) stop("OPENAI_API_KEY is not configured.", call. = FALSE)
  list(Authorization = paste("Bearer", api_key), `Content-Type` = "application/json")
}

extract_response_text <- function(resp_body) {
  if (!is.null(resp_body$output_text)) return(resp_body$output_text)
  if (!is.null(resp_body$output) && length(resp_body$output) > 0) {
    chunks <- unlist(lapply(resp_body$output, function(item) {
      if (is.null(item$content)) return(NULL)
      unlist(lapply(item$content, function(c) c$text %||% NULL))
    }))
    if (length(chunks)) return(paste(chunks, collapse = "\n"))
  }
  NULL
}

responses_body <- function(image_data_url, page_number, total_pages, base_dir = ".", config = app_config()) {
  list(
    model = config$model,
    store = isTRUE(config$allow_store),
    input = list(
      list(role = "system", content = list(list(type = "input_text", text = read_required_prompt(base_dir)))),
      list(
        role = "user",
        content = list(
          list(type = "input_text", text = read_page_context(page_number, total_pages, base_dir)),
          list(type = "input_image", image_url = image_data_url)
        )
      )
    ),
    text = list(
      format = list(
        type = "json_schema",
        name = "crf_extraction",
        strict = TRUE,
        schema = crf_schema()
      )
    )
  )
}

openai_retryable <- function(status) status %in% c(429, 500, 502, 503, 504)

call_openai_page <- function(image_path, page_number, total_pages, base_dir = ".", config = app_config()) {
  if (!requireNamespace("httr2", quietly = TRUE)) stop("Package 'httr2' is required for OpenAI API calls.", call. = FALSE)
  started <- Sys.time()
  body <- responses_body(image_to_data_url(image_path), page_number, total_pages, base_dir, config)
  attempt <- 0
  last_error <- NULL
  repeat {
    attempt <- attempt + 1
    req <- httr2::request("https://api.openai.com/v1/responses") |>
      httr2::req_headers(!!!openai_headers(config$api_key)) |>
      httr2::req_body_json(body, auto_unbox = TRUE, null = "null") |>
      httr2::req_timeout(config$timeout)
    res <- tryCatch(httr2::req_perform(req), error = identity)
    if (!inherits(res, "error")) {
      status <- httr2::resp_status(res)
      parsed <- tryCatch(httr2::resp_body_json(res, simplifyVector = FALSE), error = identity)
      if (status >= 200 && status < 300 && !inherits(parsed, "error")) {
        txt <- extract_response_text(parsed)
        if (is.null(txt)) stop("OpenAI response did not contain output text.", call. = FALSE)
        json <- jsonlite::fromJSON(txt, simplifyVector = FALSE)
        val <- validate_crf_record(json)
        if (!val$valid) stop(paste("Schema-invalid model response:", paste(val$errors, collapse = "; ")), call. = FALSE)
        return(list(
          record = normalise_json_record(json),
          raw_text = txt,
          response_id = parsed$id %||% NA_character_,
          usage = parsed$usage %||% NULL,
          duration = as.numeric(difftime(Sys.time(), started, units = "secs")),
          retries = attempt - 1
        ))
      }
      last_error <- sprintf("HTTP %s: %s", status, tryCatch(httr2::resp_body_string(res), error = function(e) ""))
      if (!openai_retryable(status)) stop(last_error, call. = FALSE)
    } else {
      last_error <- res$message
    }
    if (attempt > config$max_retries) stop(last_error, call. = FALSE)
    Sys.sleep(min(30, 2 ^ attempt + stats::runif(1, 0, 1)))
  }
}

test_openai_connection <- function(config = app_config()) {
  if (!requireNamespace("httr2", quietly = TRUE)) return(list(ok = FALSE, message = "Package httr2 is not installed."))
  if (!nzchar(config$api_key)) return(list(ok = FALSE, message = "API not configured."))
  body <- list(model = config$model, store = FALSE, input = "Reply with OK.")
  res <- tryCatch({
    req <- httr2::request("https://api.openai.com/v1/responses") |>
      httr2::req_headers(!!!openai_headers(config$api_key)) |>
      httr2::req_body_json(body, auto_unbox = TRUE) |>
      httr2::req_timeout(20)
    httr2::req_perform(req)
  }, error = identity)
  if (inherits(res, "error")) return(list(ok = FALSE, message = "Connection test failed."))
  ok <- httr2::resp_status(res) >= 200 && httr2::resp_status(res) < 300
  list(ok = ok, message = if (ok) "Connection test successful." else "Connection test failed.")
}
