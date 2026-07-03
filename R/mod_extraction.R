mod_extraction_ui <- function(id) {
  ns <- shiny::NS(id)
  bslib::page_fillable(
    bslib::card(
      bslib::card_header("3. AI extraction"),
      shiny::uiOutput(ns("status")),
      shiny::uiOutput(ns("extract_control")),
      shiny::uiOutput(ns("progress_cards")),
      DT::DTOutput(ns("page_json_table"))
    )
  )
}

mod_extraction_server <- function(id, uploaded_pages, metadata, page_records, page_audit, merged_record) {
  shiny::moduleServer(id, function(input, output, session) {
    output$status <- shiny::renderUI({
      pages <- uploaded_pages()
      if (!length(pages)) return(div(class = "alert alert-warning", strong("Not processed"), ": upload and prepare CRF pages first."))
      div(class = "alert alert-info", sprintf("%s page(s) ready. Model: %s. Prompt version: %s.", length(pages), app_config()$model, prompt_version()))
    })
    output$extract_control <- shiny::renderUI({
      pages <- uploaded_pages()
      shiny::actionButton(
        session$ns("extract"),
        if (length(pages)) "Process pages" else "Process pages locked",
        class = "btn-primary",
        disabled = if (length(pages)) NULL else "disabled"
      )
    })
    shiny::observeEvent(input$extract, {
      pages <- uploaded_pages()
      shiny::req(length(pages) > 0)
      recs <- list(); audits <- list()
      withProgress(message = "Processing CRF pages", value = 0, {
        for (i in seq_along(pages)) {
          incProgress(1 / length(pages), detail = sprintf("Processing page %s of %s", i, length(pages)))
          started <- Sys.time()
          res <- tryCatch(call_openai_page(pages[[i]], i, length(pages), base_dir = "."), error = identity)
          if (inherits(res, "error")) {
            recs[[i]] <- empty_crf_record()
            audits[[i]] <- list(page = i, status = "error", error = res$message, duration = as.numeric(difftime(Sys.time(), started, units = "secs")), image_digest = image_digest(pages[[i]]))
          } else {
            recs[[i]] <- res$record
            audits[[i]] <- list(page = i, status = "valid", response_id = res$response_id, duration = res$duration, retries = res$retries, usage = res$usage, image_digest = image_digest(pages[[i]]))
          }
        }
      })
      page_records(recs); page_audit(audits)
      statuses <- vapply(audits, `[[`, character(1), "status")
      if (all(statuses == "valid")) merged_record(merge_page_extractions(recs, statuses))
    })
    output$progress_cards <- shiny::renderUI({
      audits <- page_audit()
      if (!length(audits)) return(NULL)
      ok <- sum(vapply(audits, function(x) identical(x$status, "valid"), logical(1)))
      err <- length(audits) - ok
      div(class = "value-row",
        div(class = "value-box", h3(ok), p("Provisional pages")),
        div(class = "value-box", h3(err), p("Pages with errors")),
        div(class = "value-box", h3(prompt_version()), p("Prompt version"))
      )
    })
    output$page_json_table <- DT::renderDT({
      recs <- page_records()
      if (!length(recs)) return(NULL)
      DT::datatable(tibble::tibble(page = seq_along(recs), json = vapply(recs, json_to_pretty, character(1))), escape = TRUE, options = list(pageLength = 5))
    })
  })
}
