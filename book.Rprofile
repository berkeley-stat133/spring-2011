# Read by every R session in the book (see R_PROFILE_USER in pixi.toml).
options(
  width = 80,
  jupyter.rich_display = FALSE,   # show output as the R console does
  repr.plot.width = 6, repr.plot.height = 5, repr.plot.res = 120
)

# The Jupyter kernel formats data frames, matrices and functions its own way.
# Print them exactly as the console does, minus the <bytecode: 0x...> line, whose
# address changes on every run.
setHook(packageEvent("repr", "onLoad"), function(...) {
  as_console <- function(obj, ...) {
    out <- utils::capture.output(print(obj))
    paste(grep("^<bytecode: ", out, value = TRUE, invert = TRUE), collapse = "\n")
  }
  for (cls in c("data.frame", "matrix", "function"))
    registerS3method("repr_text", cls, as_console, envir = asNamespace("repr"))

  # The kernel lays a plot out on a pdf canvas (7x7 inches by default) and redraws it at
  # the size above. Give both the same size, or legend text no longer fits its box.
  grDevices::pdf.options(width = getOption("repr.plot.width"),
                         height = getOption("repr.plot.height"), bg = "white")
})
