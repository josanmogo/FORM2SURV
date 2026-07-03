mod_upload_ui <- function(id) {
  ns <- shiny::NS(id)
  bslib::page_fillable(
    bslib::card(
      bslib::card_header("2. Upload CRF"),
      div(
        class = "alert alert-danger demo-warning",
        strong("Public demonstration environment"),
        tags$p("Do not upload identifiable patient or surveillance data. Use only synthetic or appropriately de-identified forms unless you are authorised to use the configured institutional environment.")
      ),
      shiny::textInput(ns("record_id"), "Record ID", placeholder = "e.g. CRF_001"),
      shiny::numericInput(ns("declared_pages"), "How many pages does this CRF contain?", value = 2, min = 1, max = 20, step = 1),
      shiny::radioButtons(
        ns("mode"),
        "Upload mode",
        c(
          "Image files (JPG/JPEG/HEIF/HEIC)" = "images",
          "PDF" = "pdf",
          "Phone capture" = "camera"
        ),
        inline = TRUE
      ),
      shiny::conditionalPanel(sprintf("input['%s'] == 'images'", ns("mode")),
        shiny::fileInput(ns("images"), "Upload page image files", multiple = TRUE, accept = c(".jpg", ".jpeg", ".heif", ".heic", "image/jpeg", "image/heif", "image/heic")),
        shiny::tags$small(class = "text-muted", "Use this option for images already saved on your computer or phone.")
      ),
      shiny::conditionalPanel(sprintf("input['%s'] == 'camera'", ns("mode")),
        shiny::fileInput(ns("camera"), "Capture CRF pages with phone camera", multiple = TRUE, accept = c(".jpg", ".jpeg", ".heif", ".heic", "image/*", "image/jpeg", "image/heif", "image/heic")),
        shiny::tags$small(class = "text-muted", "On phones and tablets, this option requests the rear camera when your browser supports direct capture."),
        shiny::tags$script(shiny::HTML(sprintf("
          (function() {
            const setCapture = function() {
              const input = document.getElementById('%s');
              if (input) {
                input.setAttribute('accept', 'image/*,.jpg,.jpeg,.heif,.heic');
                input.setAttribute('capture', 'environment');
              }
            };
            setCapture();
            document.addEventListener('shiny:bound', setCapture);
          })();
        ", ns("camera"))))
      ),
      shiny::conditionalPanel(sprintf("input['%s'] == 'pdf'", ns("mode")),
        shiny::fileInput(ns("pdf"), "Upload one PDF", multiple = FALSE, accept = ".pdf")
      ),
      shiny::checkboxInput(ns("public_demo_ok"), "I confirm these files are synthetic, appropriately de-identified, or authorised for this configured environment.", FALSE),
      shiny::checkboxInput(ns("order_ok"), "The pages are in the correct order.", FALSE),
      shiny::checkboxInput(ns("quality_ok"), "I have reviewed the page quality and order.", FALSE),
      shiny::actionButton(ns("prepare"), "Prepare pages", class = "btn-primary"),
      shiny::uiOutput(ns("upload_messages")),
      shiny::uiOutput(ns("page_preview"))
    )
  )
}

mod_upload_server <- function(id, acknowledged, session_dir, uploaded_pages, metadata) {
  shiny::moduleServer(id, function(input, output, session) {
    status <- shiny::reactiveVal(NULL)
    output$upload_messages <- shiny::renderUI({
      msg <- status()
      if (is.null(msg)) return(NULL)
      cls <- if (msg$ok) "alert alert-success" else "alert alert-danger"
      div(class = cls, paste(msg$text, collapse = "\n"))
    })
    shiny::observeEvent(input$prepare, {
      if (!isTRUE(acknowledged())) {
        status(list(
          ok = FALSE,
          text = "Go to 1. Start and complete both the privacy and human-verification acknowledgements before preparing pages."
        ))
        return()
      }
      id <- safe_record_id(input$record_id)
      if (!nzchar(id)) { status(list(ok = FALSE, text = "Record ID is required and must contain safe filename characters.")); return() }
      if (!isTRUE(input$public_demo_ok)) { status(list(ok = FALSE, text = "Confirm the public demonstration data-use warning before preparing pages.")); return() }
      if (!isTRUE(input$order_ok)) { status(list(ok = FALSE, text = "Confirm that pages are in the correct order before extraction.")); return() }
      if (!isTRUE(input$quality_ok)) { status(list(ok = FALSE, text = "Confirm that you have reviewed page quality and order before preparing pages.")); return() }
      out_dir <- file.path(session_dir(), id, "pages")
      dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
      pages <- character()
      quality <- list()
      if (input$mode %in% c("images", "camera")) {
        image_files <- if (identical(input$mode, "camera")) input$camera else input$images
        val <- validate_jpeg_files(image_files, input$declared_pages)
        if (!val$valid) { status(list(ok = FALSE, text = val$errors)); return() }
        pages <- tryCatch(
          vapply(seq_len(nrow(image_files)), function(i) prepare_image(image_files$datapath[i], out_dir, i), character(1)),
          error = identity
        )
        if (inherits(pages, "error")) {
          status(list(ok = FALSE, text = paste("Image preparation failed:", pages$message)))
          return()
        }
        src_names <- image_files$name
      } else {
        val <- validate_pdf_file(input$pdf, input$declared_pages)
        if (!val$valid) { status(list(ok = FALSE, text = val$errors)); return() }
        pages <- tryCatch(render_pdf_pages(input$pdf$datapath, out_dir, app_config()$pdf_dpi), error = identity)
        if (inherits(pages, "error")) {
          status(list(ok = FALSE, text = paste("PDF rendering failed:", pages$message)))
          return()
        }
        src_names <- input$pdf$name
      }
      quality <- lapply(pages, image_quality_summary)
      uploaded_pages(pages)
      metadata(list(record_id = id, upload_mode = input$mode, declared_pages = input$declared_pages, source_files = src_names, image_quality = quality))
      status(list(ok = TRUE, text = sprintf("Prepared %s page(s) for record %s.", length(pages), id)))
    })
    output$page_preview <- shiny::renderUI({
      pages <- uploaded_pages()
      if (!length(pages)) return(NULL)
      tags$div(class = "thumb-grid", lapply(seq_along(pages), function(i) {
        q <- metadata()$image_quality[[i]] %||% list(width = NA, height = NA, size_kb = NA, warnings = "")
        tags$div(
          class = "thumb-card",
          tags$span(class = "badge bg-primary", paste("Page", i)),
          tags$img(src = base64enc::dataURI(file = pages[[i]], mime = "image/jpeg")),
          tags$p(class = "thumb-meta", sprintf("%s × %s px · %s KB", q$width, q$height, q$size_kb)),
          if (nzchar(q$warnings %||% "")) tags$p(class = "thumb-warning", q$warnings)
        )
      }))
    })
  })
}
