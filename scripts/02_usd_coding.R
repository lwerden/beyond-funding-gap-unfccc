#Join the manual coding to the USD sentences and print the counts reported in the paper.
# Input:  outputs/usd_sentences_unfccc.csv (from 01_usd_sentences.R)
#         data/usd_coding_unfccc.csv (our manual coding, one row per sentence)
# Output: outputs/usd_sentences_coded_unfccc.csv (the 291 sentences with their codes)
# Run from the project root: Rscript scripts/02_usd_coding.R

library(tidyverse)

#set paths.----
sentences_path <- "outputs/usd_sentences_unfccc.csv"
coding_path <- "data/usd_coding_unfccc.csv"
coded_path <- "outputs/usd_sentences_coded_unfccc.csv"

#load data.----
sentences <- read_csv(sentences_path, show_col_types = FALSE)  #USD sentences with their context
# codes are read as text because some amounts are ranges
coding <- read_csv(coding_path, col_types = cols(.default = "c", row_id = "i", year = "i"))  #manual codes

#Join the codes to the sentences.----
# every sentence must have exactly one code row
stopifnot(setequal(sentences$row_id, coding$row_id), !anyDuplicated(coding$row_id))

coded <- sentences |>
  left_join(coding, by = "row_id", suffix = c("", "_coding"))

# session and year must agree, or the codes sit on the wrong sentences
stopifnot(coded$cop_session == coded$cop_session_coding, coded$year == coded$year_coding)
coded <- select(coded, -cop_session_coding, -year_coding)

write_csv(coded, coded_path, na = "")

#Counts reported in the paper (Figure 3, Appendix 1).----
relevant <- coded |>
  # sentences that link USD to a funding gap, pledge or flow (Appendix 1)
  filter(relevant == "yes")

cat("Sentences reviewed:", nrow(coded), "\n")
cat("Linked to a gap, pledge or flow:", nrow(relevant), "\n")
cat("Linked to a specific policy instrument:", sum(relevant$policy_instrument == "yes"), "\n")
cat("Sessions with harmful subsidies in USD:",
    paste(unique(relevant$cop_session[relevant$subsidies == "yes"]), collapse = ", "), "\n")
# how the relevant sentences split into pledges, flows and gaps
print(count(relevant, category, name = "n"))
