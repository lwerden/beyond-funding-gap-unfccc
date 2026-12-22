# Beyond the funding gap: UNFCCC COP decision report content analysis

Code and data for Löfqvist et al. (in review), "Beyond the funding gap: enabling transformative change within climate and biodiversity finance policy".

We analyzed the UNFCCC COP decision reports from COP 1 (1995) to COP 30 (2025) for how finance is quantified in USD. The code extracts every sentence that contains "USD", with the sentence before and after it. We then reviewed and coded these sentences by hand (Supplementary Methods, Appendix 1).

## Layout

- `scripts/`: the two steps, numbered in run order.
- `data/`: our manual coding, and an empty `pdf/` folder for the decision reports (not included, see Data).
- `outputs/`: the tables the scripts write.

## Reproduce

R 4.5.0. To get the counts in the paper, run step 2 from the project root. It needs only the files in this repository:

```r
source("scripts/02_usd_coding.R")  # joins the manual coding to the sentences and prints the counts
```

To extract the sentences again from the reports:

1. Download the 90 reports with the links in `outputs/corpus_metadata_unfccc.csv`.
2. Save each one in `data/pdf/` under its `report_id`, for example `COP21_2015_UNFCCC_1.pdf`.
3. Run step 1, then step 2:

```r
source("scripts/01_usd_sentences.R")  # PDFs to USD sentences and corpus metadata
```

We analyzed the 20 COP 30 decisions as separate drafts. The links give the final COP 30 report instead, so the COP 30 rows cannot be extracted again exactly.

Packages: tidyverse, pdftools.

## Data

- `outputs/corpus_metadata_unfccc.csv`: one row per report. The 90 files cover 30 COPs; COP 6 met in two parts (`COP6` and `COP6-2`).
  - `report_id`: file name, `COP<session>_<year>_UNFCCC_<part>`. `part` numbers the documents of one session. For COP 30 it is the agenda item.
  - `symbol` and `url`: UN document symbol and a link to the report in the UN document system. For COP 30 they give the final report, published on 30 March 2026.
  - `n_usd_sentences`: sentences that contain "USD". Every report was searched, so 0 means no match.
  - `note`: marks the COP 30 drafts and the 11 reports of decisions adopted under the Kyoto Protocol at COP sessions from 2005 to 2011.
- `outputs/usd_sentences_unfccc.csv`: the 291 sentences that contain "USD", each with the sentence before and after it (`sentence_context`). They link to the metadata by `report_id`.
- `data/usd_coding_unfccc.csv`: our manual coding, one row per USD sentence, linked by `row_id`.
  - `relevant`: whether the sentence links USD to a funding gap, pledge, or financial flow. 98 of the 291 do. Repeats of a figure, and further passages on the same topic, were generally counted once. The note then names the row that was counted.
  - `category`: `pledge (total)`, `pledge (realized)`, `flows`, `total gap`, or `other` (described in `category_other`).
  - `amount_usd`: the amount as coded. Where a passage gives several figures, this can be their average, midpoint, or sum. Ranges and a few large amounts are written as text.
  - `yearly` (`yearly`, `total`, or `other`) and `reference_year`, which does not always match the year of the decision.
  - `fund_name`, `subsidies`, `policy_instrument` (linked to a specific policy instrument), and `financial_pressure` (linked to an effort to reduce broader financial pressures).
  - `note`: our coding notes, edited for clarity, where we made one.
- `outputs/usd_sentences_coded_unfccc.csv`: the 291 sentences with their codes, from step 2.

The search term is "USD". Most reports before 2004 write "US$" instead, so amounts in those reports are not among the 291 sentences.

How the sentences were coded:

- We coded most sentences in February and March 2025, and matched the codes to the final sentences by their text.
- Seven COP 30 sentences and two COP 17 sentences entered the corpus later. We coded them in December 2026, when we prepared this release.
- We recoded one COP 29 sentence because its draft had no amount (row 283).
- We corrected five amounts (rows 171, 224, 243, 259, and 274) and four `yearly` labels (rows 85, 118, 124, and 237) to match the text.
- Row 188 is an investment figure, so it is no longer coded as a subsidy.
- We recoded two COP 21 sentences, first marked as linked to a policy instrument, to "no".
- None of the seven USD sentences from the Kyoto Protocol reports is among the 98.

The decision reports are UNFCCC documents and are not redistributed here. The metadata links to each one.

## Cite

Please cite the paper: Löfqvist et al., "Beyond the funding gap: enabling transformative change within climate and biodiversity finance policy" (in review).

## License

Code, coding, and outputs: MIT + NO CLAUDE License (MITNC-1.0), see `LICENSE`. Anyone may use, change, and share them, except Anthropic, PBC and its affiliates. Quoted decision text is from the UNFCCC and is not covered by this license.

Version 1.0 was released under CC BY 4.0.
