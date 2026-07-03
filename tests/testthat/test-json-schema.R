test_that("valid complete schema records are accepted", {
  rec <- list(
    sex = "Hombre", dob_yyyy = "1949", dob_mm = "01", dob_dd = "07",
    indigenous_group = FALSE, symptom_onset_date = "2020-04-01",
    admission_date = "2020-04-02", notification_date = "2020-04-03",
    sample_taken = TRUE, sample_result = "POSITIVO", diabetes = FALSE,
    hypertension = TRUE, probable_diagnosis = "IRAG", evolution = 5L,
    icu_admission = NULL
  )
  expect_true(validate_crf_record(rec)$valid)
})

test_that("schema rejects missing and extra keys", {
  rec <- empty_crf_record()
  rec$sex <- "Mujer"
  rec$extra <- "bad"
  rec$dob_yyyy <- NULL
  rec$dob_mm <- "01"; rec$dob_dd <- "01"
  rec$indigenous_group <- NULL; rec$symptom_onset_date <- NULL
  rec$admission_date <- NULL; rec$notification_date <- NULL; rec$sample_taken <- NULL
  rec$sample_result <- NULL; rec$diabetes <- NULL; rec$hypertension <- NULL
  rec$probable_diagnosis <- NULL; rec$evolution <- NULL; rec$icu_admission <- NULL
  rec$dob_yyyy <- NULL
  rec_missing <- rec[setdiff(names(rec), "sex")]
  expect_false(validate_crf_record(rec_missing)$valid)
  expect_false(validate_crf_record(rec)$valid)
})

test_that("invalid dates, booleans, evolution, and DOB are rejected", {
  rec <- empty_crf_record()
  rec[] <- list(NULL)
  rec$dob_mm <- "1"
  expect_false(validate_crf_record(rec)$valid)
  rec <- empty_crf_record(); rec$symptom_onset_date <- "2020-99-99"
  expect_false(validate_crf_record(rec)$valid)
  rec <- empty_crf_record(); rec$diabetes <- "false"
  expect_false(validate_crf_record(rec)$valid)
  rec <- empty_crf_record(); rec$evolution <- "5"
  expect_false(validate_crf_record(rec)$valid)
})

test_that("null values are accepted and leading zeros are preserved", {
  rec <- empty_crf_record()
  rec$dob_mm <- "01"; rec$dob_dd <- "09"
  expect_true(validate_crf_record(rec)$valid)
  expect_identical(rec$dob_mm, "01")
})
