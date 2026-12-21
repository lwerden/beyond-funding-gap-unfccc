#Extract every sentence containing "USD" from the UNFCCC COP decision reports, with the sentence before and after it.
# Input:  data/pdf/*.pdf, the 90 decision reports, named COP<session>_<year>_UNFCCC_<part>.pdf (see README.md)
# Output: outputs/usd_sentences_unfccc.csv (the sentences we reviewed and coded by hand)
#         outputs/corpus_metadata_unfccc.csv (one row per report)
# Run from the project root: Rscript scripts/01_usd_sentences.R

library(tidyverse)
library(pdftools)  #for the text layer of the PDFs.

#set paths.----
pdf_folder <- "data/pdf"
sentences_path <- "outputs/usd_sentences_unfccc.csv"
metadata_path <- "outputs/corpus_metadata_unfccc.csv"
dir.create("outputs", showWarnings = FALSE)

#Read the reports.----
pdf_files <- list.files(pdf_folder, pattern = "\\.pdf$", full.names = TRUE) |>  #decision reports, COP 1 to COP 30
  # fixed sort order, because the default differs between computers and row_id depends on it
  str_sort(locale = "en")
# the PDFs are not in the repository, so stop before overwriting the outputs if any of the 90 is missing
stopifnot("Download the 90 reports to data/pdf first, see README.md" = length(pdf_files) == 90)

# text of one report as a single string
read_report <- function(pdf_file) {
  text <- paste(pdf_text(pdf_file), collapse = " ")
  # a readable text layer is mostly letters and digits (our cut-off: half); all 90 reports pass, so no OCR is needed
  chars <- gsub("\\s+", "", text)
  stopifnot(nchar(gsub("[^[:alnum:]]", "", chars)) / nchar(chars) > 0.5)
  # fix dashes and quotation marks mis-encoded in the text layer, then collapse white space
  text |>
    iconv(to = "UTF-8", sub = "") |>
    str_replace_all("â€“|Äì", "-") |>
    str_replace_all("â€”", "-") |>
    str_replace_all("â€™", "'") |>
    str_replace_all("â€œ", "\"") |>
    str_replace_all("â€\x9d", "\"") |>
    str_replace_all("\\s+", " ")
}

reports <- tibble(report_id = tools::file_path_sans_ext(basename(pdf_files)),
                  text = map_chr(pdf_files, read_report))

#USD sentences.----
# USD sentences of one report, each with its neighbors
usd_in_report <- function(text) {
  # sentences end at ., ! or ? followed by white space
  sentences <- unlist(str_split(text, "(?<=[.!?])\\s+"))
  # USD as a whole word, the currency label we found in the reports during pre-screening (Appendix 1)
  hits <- which(str_detect(sentences, "\\bUSD\\b"))
  # each hit is kept with the sentence before and after it, for context
  map_chr(hits, \(i) paste(if (i > 1) sentences[i - 1] else "",
                           sentences[i],
                           if (i < length(sentences)) sentences[i + 1] else "",
                           sep = " "))
}

usd_sentences <- reports |>
  mutate(sentence_context = map(text, usd_in_report)) |>
  select(-text) |>
  # one row per USD sentence; reports without one drop out here and return as zeros in the metadata
  unnest(sentence_context) |>
  # session, year and part come from the file name
  separate_wider_delim(report_id, delim = "_", names = c("cop_session", "year", "convention", "part"),
                       too_few = "align_start", too_many = "merge", cols_remove = FALSE) |>
  # row_id links each sentence to its codes
  mutate(row_id = row_number(), .before = 1) |>
  relocate(report_id, .after = row_id)

write_csv(usd_sentences, sentences_path, na = "")

#Corpus metadata.----
# the COP 30 drafts had no document symbol, so they get that of the final report (30 March 2026):
# these ten decisions are in Add.1, the other ten in Add.2
cop30_add1 <- paste0("COP30_2025_UNFCCC_", c("5", "6c", "8b", "8c", "8d", "8e", "8f", "9c", "12", "14"))

corpus <- reports |>
  # UN document symbol, printed on the first page of every final report
  mutate(symbol = case_when(
    report_id %in% cop30_add1 ~ "FCCC/CP/2025/12/Add.1",
    str_starts(report_id, "COP30_") ~ "FCCC/CP/2025/12/Add.2",
    .default = str_extract(text, "FCCC/(KP/CMP|CP)/\\d{4}/(L\\.)?\\d+(/Add\\.\\d+)?(/Rev\\.\\d+)?")
  )) |>
  select(-text) |>
  # session, year and part, as above
  separate_wider_delim(report_id, delim = "_", names = c("cop_session", "year", "convention", "part"),
                       too_few = "align_start", too_many = "merge", cols_remove = FALSE) |>
  # number of USD sentences in each report
  left_join(count(usd_sentences, report_id, name = "n_usd_sentences"), by = "report_id") |>
  mutate(
    # every report was searched, so no match means zero sentences
    n_usd_sentences = replace_na(n_usd_sentences, 0L),
    # the UN document system opens a report from its symbol
    url = paste0("https://docs.un.org/en/", symbol),
    note = case_when(
      cop_session == "COP30" ~ "Analyzed as a draft (advance unedited) decision; symbol and url give the final report of 30 March 2026",
      str_detect(symbol, "KP/CMP") ~ "Decisions adopted under the Kyoto Protocol (CMP)"
    )
  ) |>
  # in order of the sessions
  arrange(as.integer(year), cop_session, part) |>
  select(report_id, cop_session, year, convention, part, symbol, url, n_usd_sentences, note)

write_csv(corpus, metadata_path, na = "")

#Print the counts.----
cat(sprintf("Reports: %d, COP sessions: %d, USD sentences: %d\n",
            nrow(corpus), n_distinct(corpus$cop_session), nrow(usd_sentences)))
