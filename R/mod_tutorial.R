mod_tutorial_ui <- function(id) {
  ns <- shiny::NS(id)
  steps <- list(
    list(
      number = "1",
      title = "Start with governance and API readiness",
      menu = "1. Start",
      image = "tutorial-01-start.png",
      text = "Read the privacy and verification notice, tick the human-verification acknowledgement, and test the API connection before working with CRF pages.",
      note = "The app is designed for supervised first-pass extraction. It should not be used as an autonomous surveillance-data-entry system."
    ),
    list(
      number = "2",
      title = "Upload or capture CRF pages",
      menu = "2. Upload CRF",
      image = "tutorial-02-upload.png",
      text = "Enter a safe Record ID, declare the expected number of pages, then choose one of three routes: upload saved image files, upload one PDF, or capture pages directly with a phone camera.",
      note = "Confirm that the pages are in the correct order before pressing Prepare pages."
    ),
    list(
      number = "3",
      title = "Run AI extraction",
      menu = "3. AI extraction",
      image = "tutorial-03-extraction.png",
      text = "Process the prepared pages. FORM2SURV extracts each page independently, validates the structured JSON, and shows a progress notification while the model is running.",
      note = "Extraction results are provisional until a human reviewer checks them against the source CRF."
    ),
    list(
      number = "4",
      title = "Verify and approve the record",
      menu = "4. Human verification",
      image = "tutorial-04-review.png",
      text = "Compare each proposed value with the CRF image, correct fields when needed, add reviewer comments if useful, and approve only after the comparison is complete.",
      note = "Approved JSON is the reviewed record. Audit and bundle downloads are intentionally not exposed in this streamlined interface."
    ),
    list(
      number = "5",
      title = "Build the database output",
      menu = "5. Build database",
      image = "tutorial-05-database.png",
      text = "Combine approved session records or upload previously approved FORM2SURV JSON files, preview the row-based database, and download the final CSV.",
      note = "Only reviewed records should be incorporated into surveillance databases or downstream analysis."
    )
  )

  bslib::page_fillable(
    div(
      class = "tutorial-hero",
      h1("How to use FORM2SURV")
    ),
    div(
      class = "tutorial-grid",
      lapply(steps, function(step) {
        bslib::card(
          class = "tutorial-card",
          div(class = "tutorial-step-label", paste("Step", step$number), span(step$menu)),
          h2(step$title),
          tags$img(src = step$image, class = "tutorial-shot", alt = paste(step$title, "screenshot")),
          p(step$text),
          div(class = "tutorial-note", step$note)
        )
      })
    ),
    bslib::card(
      class = "notice-card",
      bslib::card_header("Recommended use"),
      tags$p("Use FORM2SURV when paper or photographed CRFs need to be converted into structured data, but keep a human reviewer in control of final approval."),
      tags$p("For routine surveillance, validate records before database entry. For emergency or surge use, clearly label outputs as provisional until reviewed.")
    )
  )
}
