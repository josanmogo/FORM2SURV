test_that("Responses request body contains image, schema, prompt version contract", {
  body <- responses_body("data:image/jpeg;base64,abc", 1, 2, base_dir = "../..", config = modifyList(app_config(), list(api_key = "x")))
  expect_equal(body$store, FALSE)
  expect_equal(body$text$format$type, "json_schema")
  expect_true(body$text$format$strict)
  expect_equal(body$text$format$schema$additionalProperties, FALSE)
  content <- body$input[[2]]$content
  expect_equal(content[[2]]$type, "input_image")
})

test_that("transient status codes are retryable only when appropriate", {
  expect_true(openai_retryable(429))
  expect_true(openai_retryable(500))
  expect_false(openai_retryable(401))
  expect_false(openai_retryable(400))
})
