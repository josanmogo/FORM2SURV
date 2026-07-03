mod_database_ui <- function(id) {
  ns <- shiny::NS(id)
  bslib::page_fillable(
    bslib::card(
      bslib::card_header("5. Build database"),
      shiny::fileInput(ns("jsons"), "Upload approved FORM2SURV JSON files", multiple = TRUE, accept = ".json"),
      shiny::actionButton(ns("build"), "Build database preview", class = "btn-primary"),
      shiny::uiOutput(ns("summary")),
      DT::DTOutput(ns("preview")),
      DT::DTOutput(ns("invalid")),
      shiny::downloadButton(ns("download_csv"), "Download database CSV")
    )
  )
}

mod_database_server <- function(id, approved_records) {
  shiny::moduleServer(id, function(input, output, session) {
    db <- shiny::reactiveVal(NULL)
    invalid <- shiny::reactiveVal(tibble::tibble(filename = character(), reason = character()))
    summary_counts <- shiny::reactiveVal(list(uploaded = 0, valid = 0, invalid = 0, duplicated = 0, included = 0))
    shiny::observeEvent(input$build, {
      uploaded <- read_existing_jsons(input$jsons)
      records <- c(approved_records(), uploaded$valid)
      duplicated_ids <- names(records)[duplicated(names(records))]
      if (length(duplicated_ids)) {
        invalid(dplyr::bind_rows(uploaded$invalid, tibble::tibble(filename = duplicated_ids, reason = "Duplicate Record ID; rename or exclude before export.")))
        records <- records[!duplicated(names(records))]
      } else invalid(uploaded$invalid)
      if (!length(records)) {
        invalid(dplyr::bind_rows(invalid(), tibble::tibble(filename = "", reason = "No approved records available. Approve a record or upload approved FORM2SURV JSON files before building the database.")))
      }
      summary_counts(list(
        uploaded = if (is.null(input$jsons)) 0 else nrow(input$jsons),
        valid = length(uploaded$valid),
        invalid = nrow(uploaded$invalid),
        duplicated = length(duplicated_ids),
        included = length(records)
      ))
      db(if (length(records)) build_database(records) else tibble::tibble())
    })
    output$summary <- shiny::renderUI({
      data <- db()
      counts <- summary_counts()
      div(class = "value-row",
        div(class = "value-box", h3(counts$uploaded), p("JSON files supplied")),
        div(class = "value-box", h3(counts$valid), p("Valid uploaded records")),
        div(class = "value-box", h3(counts$invalid), p("Invalid uploaded records")),
        div(class = "value-box", h3(counts$duplicated), p("Duplicate Record IDs")),
        div(class = "value-box", h3(if (is.null(data)) 0 else nrow(data)), p("Final database rows")),
        div(class = "value-box", h3(length(approved_records())), p("Approved session records"))
      )
    })
    output$preview <- DT::renderDT({ DT::datatable(db(), options = list(scrollX = TRUE), rownames = FALSE) })
    output$invalid <- DT::renderDT({ DT::datatable(invalid(), rownames = FALSE) })
    output$download_csv <- shiny::downloadHandler(
      filename = function() paste0("FORM2SURV_database_", format(Sys.time(), "%Y-%m-%d_%H%M"), ".csv"),
      content = function(file) readr::write_csv(db(), file, na = "")
    )
  })
}
