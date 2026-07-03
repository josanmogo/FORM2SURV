field_input <- function(ns, field, value) {
  id <- ns(paste0("field_", field))
  if (field == "sex") return(shiny::selectInput(id, NULL, choices = stats::setNames(c("", "Mujer", "Hombre"), c("", "Mujer", "Hombre")), selected = value %||% ""))
  if (field %in% bool_fields()) return(shiny::selectInput(id, NULL, choices = stats::setNames(c("", "TRUE", "FALSE"), c("", "true", "false")), selected = if (is.null(value)) "" else toupper(as.character(value))))
  if (field == "evolution") return(shiny::numericInput(id, NULL, value = value %||% NA, min = 1, max = 9, step = 1))
  shiny::textInput(id, NULL, value = value %||% "")
}

coerce_verified_value <- function(field, value) {
  if (is.null(value) || identical(value, "") || is.na(value)) return(NULL)
  if (field %in% bool_fields()) return(identical(value, "TRUE"))
  if (field == "evolution") return(as.integer(value))
  as.character(value)
}

mod_review_ui <- function(id) {
  ns <- shiny::NS(id)
  bslib::page_fillable(
    bslib::card(
      bslib::card_header("4. Human verification"),
      div(class = "alert alert-warning", "AI output is provisional until approved by a human reviewer."),
      shiny::uiOutput(ns("review_ui")),
      shiny::textInput(ns("reviewer"), "Reviewer initials or reviewer ID"),
      shiny::checkboxInput(ns("pages_reviewed"), "I have reviewed all source CRF pages.", FALSE),
      shiny::checkboxInput(ns("compared"), "I have compared the extracted values with the source CRF.", FALSE),
      shiny::actionButton(ns("approve"), "Approve record", class = "btn-success"),
      shiny::uiOutput(ns("approval_status")),
      shiny::downloadButton(ns("download_json"), "Download approved JSON")
    )
  )
}

mod_review_server <- function(id, metadata, page_records, page_audit, merged_record, approved_records) {
  shiny::moduleServer(id, function(input, output, session) {
    approved <- shiny::reactiveVal(FALSE)
    audit <- shiny::reactiveVal(NULL)
    verified <- shiny::reactiveVal(NULL)
    output$review_ui <- shiny::renderUI({
      m <- merged_record()
      if (is.null(m)) return(div(class = "alert alert-info", "Complete extraction first."))
      rows <- lapply(crf_fields(), function(field) {
        vals <- lapply(seq_along(page_records()), function(i) page_records()[[i]][[field]])
        status <- m$field_status[[field]]$status
        tags$tr(
          tags$td(
            field,
            if (field %in% priority_fields()) tags$span(class = "priority-field", "Priority verification field")
          ),
          tags$td(paste(vapply(vals, function(x) if (is.null(x)) "null" else as.character(x), character(1)), collapse = " | ")),
          tags$td(if (is.null(m$final[[field]])) "null" else as.character(m$final[[field]])),
          tags$td(status),
          tags$td(field_input(session$ns, field, m$final[[field]])),
          tags$td(
            shiny::selectInput(session$ns(paste0("review_status_", field)), NULL, choices = c("Confirmed" = "confirmed", "Corrected" = "corrected", "Uncertain" = "uncertain"), selected = "confirmed"),
            shiny::textInput(session$ns(paste0("comment_", field)), NULL, "")
          )
        )
      })
      tags$div(class = "review-layout",
        tags$div(class = "source-panel",
          tags$h3("Source CRF pages"),
          lapply(seq_along(page_records()), function(i) {
            tags$div(class = "thumb-card", tags$span(class = "badge bg-primary", paste("Page", i)), tags$p("Prepared source image retained for review."))
          })
        ),
        tags$table(class = "table table-sm review-table",
          tags$thead(tags$tr(tags$th("Field"), tags$th("Page values"), tags$th("AI value"), tags$th("Merge status"), tags$th("Reviewer value"), tags$th("Review status and comment"))),
          tags$tbody(rows)
        )
      )
    })
    shiny::observeEvent(input$approve, {
      m <- merged_record(); shiny::req(m)
      uncertain <- vapply(crf_fields(), function(field) identical(input[[paste0("review_status_", field)]], "uncertain"), logical(1))
      if (!nzchar(input$reviewer) || !isTRUE(input$pages_reviewed) || !isTRUE(input$compared) || any(uncertain)) {
        output$approval_status <- shiny::renderUI(div(class = "alert alert-danger", "Reviewer ID, all-pages review, field comparison, and resolution of uncertain fields are required before approval."))
        return()
      }
      final <- empty_crf_record(); comments <- list(); edits <- list()
      field_reviews <- list()
      for (field in crf_fields()) {
        val <- coerce_verified_value(field, input[[paste0("field_", field)]])
        final[[field]] <- val
        comments[[field]] <- input[[paste0("comment_", field)]] %||% ""
        field_reviews[[field]] <- list(
          original_ai_value = m$final[[field]],
          final_reviewer_value = val,
          changed = !identical(val, m$final[[field]]),
          review_status = input[[paste0("review_status_", field)]],
          reviewer_comment = comments[[field]]
        )
        if (!identical(val, m$final[[field]])) edits[[field]] <- list(proposed = m$final[[field]], verified = val)
      }
      val <- validate_crf_record(final)
      if (!val$valid) {
        output$approval_status <- shiny::renderUI(div(class = "alert alert-danger", paste(val$errors, collapse = "; ")))
        return()
      }
      meta <- metadata()
      approved_payload <- list(
        form2surv_approval = list(
          approved = TRUE,
          app_version = app_version(),
          schema_version = schema_version(),
          prompt_version = prompt_version(),
          record_id = meta$record_id,
          approval_timestamp = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
          reviewer_id = input$reviewer,
          field_reviews = field_reviews
        ),
        record = final
      )
      verified(approved_payload)
      audit(list(
        form2surv_version = app_version(),
        schema_version = schema_version(),
        template = template_name(),
        prompt_version = prompt_version(),
        prompt_checksum = prompt_checksum("."),
        record_id = meta$record_id,
        model = app_config()$model,
        approved = TRUE,
        approval_timestamp = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
        reviewer_id = input$reviewer,
        page_audit = page_audit(),
        page_extractions = page_records(),
        deterministic_merge = m,
        manual_edits = edits,
        reviewer_comments = comments,
        field_reviews = field_reviews
      ))
      records <- approved_records(); records[[meta$record_id]] <- approved_payload; approved_records(records)
      approved(TRUE)
      output$approval_status <- shiny::renderUI(div(class = "alert alert-success", "Record approved. It may now be downloaded or included in the database."))
    })
    output$download_json <- shiny::downloadHandler(
      filename = function() paste0(metadata()$record_id, ".json"),
      content = function(file) writeLines(json_to_pretty(verified()), file, useBytes = TRUE)
    )
  })
}
