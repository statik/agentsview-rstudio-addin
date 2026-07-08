test_that("addins.dcf is valid DCF with the required fields", {
  dcf_path <- system.file("rstudio", "addins.dcf", package = "agentsviewr")
  expect_true(file.exists(dcf_path))

  dcf <- read.dcf(dcf_path)
  expect_true(all(c("Name", "Description", "Binding", "Interactive") %in%
                    colnames(dcf)))
  expect_true(all(dcf[, "Interactive"] %in% c("true", "false")))
  expect_false(anyDuplicated(dcf[, "Name"]) > 0)
})

test_that("every addin binding is an exported function", {
  dcf_path <- system.file("rstudio", "addins.dcf", package = "agentsviewr")
  dcf <- read.dcf(dcf_path)

  exports <- getNamespaceExports("agentsviewr")
  for (binding in dcf[, "Binding"]) {
    expect_true(binding %in% exports,
                label = paste0("binding '", binding, "' is exported"))
    expect_true(is.function(get(binding, envir = asNamespace("agentsviewr"))),
                label = paste0("binding '", binding, "' is a function"))
  }
})
