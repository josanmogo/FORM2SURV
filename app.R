required <- c("shiny", "bslib", "jsonlite", "base64enc", "dplyr", "purrr", "tibble", "readr", "stringr", "fs", "glue", "digest", "DT", "htmltools")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) {
  stop("Missing required packages: ", paste(missing, collapse = ", "), ". Run install.packages('renv'); renv::restore().", call. = FALSE)
}

if (file.exists(".Renviron")) {
  readRenviron(".Renviron")
}

library(shiny)
library(bslib)

invisible(lapply(list.files("R", pattern = "\\.R$", full.names = TRUE), source))
read_required_prompt(".")
pc <- product_config()

workflow_strip <- function() {
  div(
    class = "workflow-strip",
    img(
      src = "form2surv-workflow.jpg",
      class = "workflow-image",
      alt = "FORM2SURV workflow: Paper CRF to image or PDF capture, AI-assisted extraction, human verification, approved JSON, and consolidated CSV"
    )
  )
}

about_panel <- function(config) {
  bslib::accordion(
    id = "about_form2surv",
    open = FALSE,
    bslib::accordion_panel(
      "About FORM2SURV",
      div(class = "about-grid",
        div(strong("Application name"), span(config$app_name)),
        div(strong("Application version"), span(config$app_version)),
        div(strong("Release date"), span(config$release_date)),
        div(strong("Prompt configuration"), span(config$prompt_version)),
        div(strong("JSON-schema version"), span(config$schema_version)),
        div(strong("Model/API configuration"), span(app_config()$model)),
        div(strong("Deployment environment"), span(if (nzchar(Sys.getenv("R_CONFIG_ACTIVE", ""))) Sys.getenv("R_CONFIG_ACTIVE") else "Local or hosted Shiny runtime")),
        div(strong("Validation status"), span(config$validation_status)),
        div(strong("Intended use"), span(config$intended_use)),
        div(strong("Not intended for"), span(config$prohibited_use)),
        div(strong("Author and affiliation"), span(paste(config$author, config$affiliation, sep = ", "))),
        div(strong("Source code"), span(config$repository_url))
      )
    )
  )
}

app_footer <- function(config) {
  div(
    class = "app-footer",
    div(
      class = "footer-copy",
      div("Human verification is required before surveillance use."),
      div(class = "author-caption", paste0("Author: ", config$author, ", as part of capstone project for obtaining MPH degree at ", config$affiliation, ".")),
      div(class = "author-caption", paste0("Contact: ", config$contact))
    ),
    img(src = "vanke-school-logo.png", class = "footer-logo", alt = "Vanke School of Public Health, Tsinghua University logo")
  )
}

with_app_footer <- function(content, config) {
  tagList(
    content,
    app_footer(config)
  )
}

ui <- bslib::page_navbar(
  title = div(
    class = "navbar-title-wrap",
    img(src = "form2surv-mark.svg", class = "nav-mark", alt = ""),
    span("FORM2SURV"),
    span(
      class = "navbar-start-cue",
      span("Click here to start"),
      span(class = "navbar-start-arrow", "→")
    )
  ),
  theme = bslib::bs_theme(version = 5, bootswatch = "flatly", primary = "#5B2A86", base_font = bslib::font_google("Inter")),
  header = tagList(
    tags$head(tags$link(rel = "stylesheet", href = "styles.css")),
    div(
      class = "app-hero",
      img(src = "form2surv-mark.svg", class = "app-hero-mark", alt = "FORM2SURV mark"),
      div(
        class = "app-hero-copy",
        h1("FORM2SURV"),
        h2("An AI-Assisted Paper-to-Digital Toolkit for Case-Based Public Health Surveillance"),
        p("FORM2SURV is a human-supervised toolkit that converts images or PDF files of paper public health surveillance case report forms into provisional structured records. Each extracted record must be verified and approved by a human reviewer before it is exported or included in a database."),
        p("FORM2SURV is designed to reduce the paper-to-digital bottleneck in hybrid case-based surveillance systems while preserving human accountability for final data quality.")
      )
    ),
    workflow_strip(),
    about_panel(pc)
  ),
  nav_panel("Tutorial", with_app_footer(mod_tutorial_ui("tutorial"), pc)),
  nav_panel("1. Start", with_app_footer(mod_home_ui("home"), pc)),
  nav_panel("2. Upload CRF", with_app_footer(mod_upload_ui("upload"), pc)),
  nav_panel("3. AI extraction", with_app_footer(mod_extraction_ui("extract"), pc)),
  nav_panel("4. Human verification", with_app_footer(mod_review_ui("review"), pc)),
  nav_panel("5. Build database", with_app_footer(mod_database_ui("database"), pc))
)

server <- function(input, output, session) {
  session_dir <- shiny::reactiveVal(new_session_dir())
  session$onSessionEnded(function() cleanup_session_dir(shiny::isolate(session_dir())))
  acknowledged <- shiny::reactiveVal(FALSE)
  uploaded_pages <- shiny::reactiveVal(character())
  metadata <- shiny::reactiveVal(list())
  page_records <- shiny::reactiveVal(list())
  page_audit <- shiny::reactiveVal(list())
  merged_record <- shiny::reactiveVal(NULL)
  approved_records <- shiny::reactiveVal(list())

  mod_home_server("home", acknowledged)
  mod_upload_server("upload", acknowledged, session_dir, uploaded_pages, metadata)
  mod_extraction_server("extract", uploaded_pages, metadata, page_records, page_audit, merged_record)
  mod_review_server("review", metadata, page_records, page_audit, merged_record, approved_records)
  mod_database_server("database", approved_records)
}

shiny::shinyApp(ui, server)
