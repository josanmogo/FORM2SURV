setwd(dirname(normalizePath(sys.frame(1)$ofile %||% "app.R")))
readRenviron(".Renviron")
shiny::runApp(".", host = "127.0.0.1", port = 3867, launch.browser = TRUE)
