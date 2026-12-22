# reads: nothing · writes: nothing on its own; build scripts call these after typing

#### DATA-VALIDATION HELPERS ####

html_escape <- function(x) {
  x <- gsub("&", "&amp;", as.character(x), fixed = TRUE)
  x <- gsub("<", "&lt;",  x, fixed = TRUE)
  x <- gsub(">", "&gt;",  x, fixed = TRUE)
  x
}

# One row of column classes and one of their possible values, shown under the header:
# numeric -> [min to max]; freetext -> blank; other -> distinct values, or a count if > 6.
describe_class_row <- function(df) {
  map_chr(df, ~ class(.x)[1])
}

describe_values_row <- function(df, freetext_cols = character()) {
  map_chr(names(df), function(col) {
    x <- df[[col]]
    if (col %in% freetext_cols) return("")
    if (all(is.na(x))) return("all NA")
    if (is.numeric(x)) return(paste0("[", min(x, na.rm = TRUE), " to ", max(x, na.rm = TRUE), "]"))
    vals <- sort(unique(as.character(x[!is.na(x)])))
    if (length(vals) > 6) return(paste(length(vals), "distinct values"))
    paste(vals, collapse = ", ")
  })
}

validation_report_css <- "
body { font-family: -apple-system, Segoe UI, Helvetica, Arial, sans-serif;
       max-width: 1100px; margin: 2rem auto; padding: 0 1rem; color: #222; }
h1 { border-bottom: 2px solid #333; padding-bottom: 0.3rem; }
h2 { margin-top: 2rem; color: #333; }
table { border-collapse: separate; border-spacing: 0; margin: 0.5rem 0 1.5rem; font-size: 0.9rem; }
th, td { border: 1px solid #ddd; padding: 4px 10px; text-align: left; white-space: nowrap; }
tbody tr:nth-child(even) { background: #f6f6f6; }
tbody tr:hover { background: #eef4fb; }
.scroll-x { overflow: auto; max-height: 20rem; border: 1px solid #ddd; margin-bottom: 1.5rem; }
.scroll-x table { margin: 0; border: none; }
.scroll-x thead th,
.scroll-x thead td { position: sticky; z-index: 3; }
.scroll-x thead tr:nth-child(1) th { top: 0; background: #333; color: #fff; }
.scroll-x thead tr:nth-child(2) td { top: 2em; background: #e2e6ea; }
.scroll-x thead tr:nth-child(3) td { top: 4em; background: #e2e6ea; }
.meta-row { background: #e2e6ea !important; font-style: italic; }
"

# `dictionary` is accepted and not rendered; it documents each column in the build script.
write_data_validation_report <- function(df, dictionary, name, freetext_cols = character(),
                                         suffix = "raw", prefix) {
  class_row  <- html_escape(describe_class_row(df))
  values_row <- html_escape(describe_values_row(df, freetext_cols))
  meta_row   <- function(cells) {
    paste0("<tr class=\"meta-row\">", paste0("<td>", cells, "</td>", collapse = ""), "</tr>")
  }

  table_html <- paste(kable(df, format = "html"), collapse = "\n") |>
    str_replace("</thead>", paste0(meta_row(class_row), "\n", meta_row(values_row), "\n</thead>"))

  report_html <- c(
    "<html><head><meta charset=\"UTF-8\">",
    paste0("<title>Data type validation: ", html_escape(name), "</title>"),
    paste0("<style>", validation_report_css, "</style></head><body>"),
    paste0("<h1>Data type validation: ", html_escape(name), "</h1>"),
    paste0("<h2>Data (", nrow(df), " rows)</h2>"),
    "<div class=\"scroll-x\">", table_html, "</div>",
    "</body></html>"
  )
  report_dir <- if (identical(suffix, "processed")) reports_processed_dir else reports_raw_dir
  filename   <- paste0(prefix, "data-validation-", name, "-", suffix, ".html")
  writeLines(report_html, file.path(report_dir, filename))
}
