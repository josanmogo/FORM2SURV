test_that("declared JPEG page count is enforced", {
  tmp <- tempfile(fileext = ".jpg")
  writeBin(as.raw(c(255, 216, 255, 217)), tmp)
  files <- data.frame(name = c("a.jpg", "b.jpg", "c.jpg"), datapath = c(tmp, tmp, tmp))
  expect_true(validate_jpeg_files(files, 3)$valid)
  expect_false(validate_jpeg_files(files[1:2, ], 3)$valid)
  expect_false(validate_jpeg_files(files, 4)$valid)
})

test_that("HEIF and HEIC extensions are accepted", {
  tmp <- tempfile(fileext = ".heic")
  writeBin(as.raw(c(0, 0, 0, 0)), tmp)
  files <- data.frame(name = c("a.heif", "b.heic"), datapath = c(tmp, tmp))
  expect_true(validate_jpeg_files(files, 2)$valid)
})

test_that("invalid image extension is rejected", {
  tmp <- tempfile(fileext = ".txt")
  writeLines("x", tmp)
  files <- data.frame(name = "a.txt", datapath = tmp)
  expect_false(validate_jpeg_files(files, 1)$valid)
})
