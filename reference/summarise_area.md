# Per-peptide Area mean/sd/%CV summary by group

Per-peptide Area mean/sd/%CV summary by group

## Usage

``` r
summarise_area(input, by)
```

## Arguments

- input:

  A `pep_all`-shaped data frame with `Accession`, `Peptide`, `Charge`,
  `Area` columns.

- by:

  Additional grouping variable (e.g. `Condition`, `BioReplicate`), used
  with tidy evaluation.

  An `Area` of 0 (or below) is treated as missing, as the loaders do for
  `Log2Area`: it is not counted in `Count` and does not enter the mean,
  sd or CV. Counting it as a measurement would make one replicate at 0
  inflate the CV of an otherwise reproducible peptide.

## Value

A data frame with one row per `Accession`/`Peptide`/`Charge`/`by` group
and columns `Count` (replicates with an `Area` \> 0), `Area_mean`,
`Area_sd`, `Area_CV`, `Area_CV_perc`. The CV is `NA` for a group with
fewer than two quantified replicates.

## Examples

``` r
if (FALSE) { # \dontrun{
summarise_area(pep_all, Condition)
} # }
```
