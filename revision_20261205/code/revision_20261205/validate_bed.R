#!/usr/bin/env Rscript
# Validate the hand-rolled BED reader + allele alignment against summary-stat EAF.
DIR <- "C:/a3work/x1_final"
src <- readLines(file.path(DIR, "x1_coloc_local.R"))
eval(parse(text = src[1:(grep("^res <- list\\(\\)", src) - 1L)]), envir = globalenv())

# re-derive genotype matrix for FTO SNPs to get panel MAF
snps <- read_coffee("FTO")$SNP
b <- read_bim[unique(snps), on = "SNP", nomatch = 0]
b <- b[!is.na(pos) & !duplicated(SNP)]
con <- file(BED, "rb"); readBin(con, "raw", 3L)
G <- matrix(NA_integer_, nrow = n_fam, ncol = nrow(b))
for (j in seq_len(nrow(b))) {
  seek(con, where = 3 + (b$bed_idx[j] - 1) * bytes_per_snp, origin = "start")
  raw <- readBin(con, "raw", bytes_per_snp)
  for (i in seq_len(n_fam)) {
    code <- bitwAnd(bitwShiftR(as.integer(raw[(i - 1) %/% 4 + 1]), 2 * ((i - 1) %% 4)), 3L)
    G[i, j] <- if (code == 0L) 0L else if (code == 1L) NA_integer_ else if (code == 2L) 1L else 2L
  }
}
close(con)
colnames(G) <- b$SNP
mf <- colMeans(G, na.rm = TRUE) / 2
miss <- colMeans(is.na(G))
cat("n SNP =", ncol(G), " n ind =", nrow(G), "\n")
cat("panel MAF quantiles:\n"); print(round(quantile(pmin(mf, 1 - mf), c(0, .25, .5, .75, 1), na.rm = TRUE), 4))
cat("missingness: mean =", round(mean(miss), 4), " max =", round(max(miss), 4), "\n")

cf <- read_coffee("FTO")
mm <- merge(data.table(SNP = b$SNP, maf_panel = pmin(mf, 1 - mf)),
            cf[, .(SNP, maf_sum = pmin(eaf, 1 - eaf))], by = "SNP")
cat("n overlap =", nrow(mm), "\n")
cat("Pearson r(MAF_panel, MAF_sumstats) =", round(cor(mm$maf_panel, mm$maf_sum), 4), "\n")
cat("median |diff| =", round(median(abs(mm$maf_panel - mm$maf_sum)), 4), "\n")
cat("share with |diff| < 0.10 =", round(mean(abs(mm$maf_panel - mm$maf_sum) < 0.10), 3), "\n")
cat("\nworst 5:\n"); print(head(mm[order(-abs(maf_panel - maf_sum))], 5))

# is any SNP monomorphic in the panel (would give NaN LD)?
mono <- names(which(pmin(mf, 1 - mf) < 0.005))
cat("\nmonomorphic-ish SNPs in panel (<0.005):", length(mono), "\n")
if (length(mono)) print(head(mono, 10))
