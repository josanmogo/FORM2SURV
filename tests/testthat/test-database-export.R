test_that("database export creates exact column order and preserves strings", {
  rec <- empty_crf_record()
  rec$dob_mm <- "01"; rec$dob_dd <- "09"; rec$sample_taken <- FALSE
  db <- build_database(list(CRF_001 = rec))
  expect_identical(names(db), c("record_id", crf_fields()))
  expect_identical(db$dob_mm, "01")
  expect_identical(db$sample_taken, "FALSE")
})

test_that("approved FORM2SURV JSON is accepted for database building", {
  rec <- empty_crf_record()
  rec$dob_mm <- "01"
  payload <- list(
    form2surv_approval = list(approved = TRUE, schema_version = schema_version()),
    record = rec
  )
  tmp <- tempfile(fileext = ".json")
  writeLines(json_to_pretty(payload), tmp)
  files <- data.frame(name = "CRF_001.json", datapath = tmp)
  res <- read_existing_jsons(files)
  expect_length(res$valid, 1)
  db <- build_database(res$valid)
  expect_identical(db$record_id, "CRF_001")
  expect_identical(db$dob_mm, "01")
})

test_that("unapproved and incompatible JSON files are rejected", {
  rec <- empty_crf_record()
  unapproved <- tempfile(fileext = ".json")
  writeLines(json_to_pretty(rec), unapproved)
  bad_schema <- tempfile(fileext = ".json")
  writeLines(json_to_pretty(list(form2surv_approval = list(approved = TRUE, schema_version = "old"), record = rec)), bad_schema)
  files <- data.frame(name = c("unapproved.json", "old.json"), datapath = c(unapproved, bad_schema))
  res <- read_existing_jsons(files)
  expect_length(res$valid, 0)
  expect_equal(nrow(res$invalid), 2)
})

test_that("malformed JSON is excluded and reported", {
  tmp <- tempfile(fileext = ".json")
  writeLines("{bad", tmp)
  files <- data.frame(name = "bad.json", datapath = tmp)
  res <- read_existing_jsons(files)
  expect_length(res$valid, 0)
  expect_equal(nrow(res$invalid), 1)
})
