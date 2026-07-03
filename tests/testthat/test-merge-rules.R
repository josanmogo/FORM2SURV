test_that("all null produces null", {
  res <- merge_field_values(list(NULL, NULL))
  expect_null(res$value)
  expect_false(res$conflict)
})

test_that("one non-null and repeated identical values are retained", {
  expect_identical(merge_field_values(list(NULL, "A"))$value, "A")
  expect_identical(merge_field_values(list("A", "A"))$value, "A")
})

test_that("conflicting values produce null and conflict", {
  res <- merge_field_values(list("A", "B"))
  expect_null(res$value)
  expect_true(res$conflict)
})

test_that("false and zero are legitimate non-null values", {
  expect_identical(merge_field_values(list(FALSE, NULL))$value, FALSE)
  expect_identical(merge_field_values(list(0L, NULL))$value, 0L)
})

test_that("failed pages block finalisation", {
  res <- merge_field_values(list("A", "A"), page_status = c("valid", "error"))
  expect_true(res$conflict)
  expect_match(res$status, "Blocked")
})
