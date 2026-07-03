crf_schema <- function() {
  list(
    type = "object",
    properties = list(
      sex = list(type = list("string", "null"), enum = list("Mujer", "Hombre", NULL)),
      dob_yyyy = list(type = list("string", "null"), pattern = "^[0-9]{4}$"),
      dob_mm = list(type = list("string", "null"), pattern = "^(0[1-9]|1[0-2])$"),
      dob_dd = list(type = list("string", "null"), pattern = "^(0[1-9]|[12][0-9]|3[01])$"),
      indigenous_group = list(type = list("boolean", "null")),
      symptom_onset_date = list(type = list("string", "null"), format = "date"),
      admission_date = list(type = list("string", "null"), format = "date"),
      notification_date = list(type = list("string", "null"), format = "date"),
      sample_taken = list(type = list("boolean", "null")),
      sample_result = list(type = list("string", "null")),
      diabetes = list(type = list("boolean", "null")),
      hypertension = list(type = list("boolean", "null")),
      probable_diagnosis = list(type = list("string", "null")),
      evolution = list(type = list("integer", "null")),
      icu_admission = list(type = list("boolean", "null"))
    ),
    required = as.list(crf_fields()),
    additionalProperties = FALSE
  )
}

write_schema_file <- function(path = "schema/crf_extraction.schema.json") {
  jsonlite::write_json(crf_schema(), path, auto_unbox = TRUE, pretty = TRUE, null = "null")
}
