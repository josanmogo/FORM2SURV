mod_home_ui <- function(id) {
  ns <- shiny::NS(id)
  bslib::page_fillable(
    bslib::card(
      class = "notice-card",
      bslib::card_header("Privacy and verification notice"),
      shiny::tags$p("Do not upload identifiable health information unless you are authorised to process it using the configured institutional environment. For demonstrations, use synthetic or appropriately de-identified forms."),
      shiny::checkboxInput(ns("privacy_ok"), "I understand that this public demonstration environment must use only synthetic or appropriately de-identified forms unless I am authorised to use the configured institutional environment.", FALSE),
      shiny::checkboxInput(ns("verify_ok"), "I understand that all AI-generated values are provisional and require comparison with the source CRF.", FALSE),
      shiny::uiOutput(ns("api_status")),
      shiny::actionButton(ns("test_api"), "Test API connection", class = "btn-outline-primary"),
      shiny::verbatimTextOutput(ns("api_test_result"))
    )
  )
}

mod_home_server <- function(id, acknowledged) {
  shiny::moduleServer(id, function(input, output, session) {
    shiny::observe({ acknowledged(isTRUE(input$privacy_ok) && isTRUE(input$verify_ok)) })
    output$api_status <- shiny::renderUI({
      cls <- if (nzchar(app_config()$api_key)) "badge bg-success" else "badge bg-danger"
      shiny::span(class = cls, api_status())
    })
    output$api_test_result <- shiny::renderText("")
    shiny::observeEvent(input$test_api, {
      res <- test_openai_connection()
      output$api_test_result <- shiny::renderText(res$message)
    })
  })
}
