#!/usr/bin/env Rscript
# Reproduce the published coloc.abf numbers on the FULL merged SNP set
# (no reference-panel restriction, no palindromic filtering) -> should match
# Supplement Table S8 / S13 (FTO Nielsen 0.894, FinnGen R13 0.906,
# CYP1A1-CYP1A2 H1 0.957/H4 0.005, AHR H1 0.931/H4 0.008).
DIR <- "C:/a3work/x1_final"
src <- readLines(file.path(DIR, "x1_coloc_local.R"))
eval(parse(text = src[1:(grep("^res <- list\\(\\)", src) - 1L)]), envir = globalenv())

full_abf <- function(region, af) {
  a <- read_coffee(region)
  b <- if (af == "Nielsen") read_af_nielsen(region) else read_af_r13()
  m <- harmonise(a, b)
  m <- m[is.finite(beta.a) & is.finite(se.a) & is.finite(beta.b) & is.finite(se.b) &
           is.finite(eaf.a) & is.finite(eaf.b) & se.a > 0 & se.b > 0]
  d1 <- list(snp = m$SNP, beta = m$beta.a, varbeta = m$se.a^2,
             MAF = pmin(m$eaf.a, 1 - m$eaf.a), type = "quant", sdY = 1, N = 428860)
  d2 <- list(snp = m$SNP, beta = m$beta.b, varbeta = m$se.b^2,
             MAF = pmin(m$eaf.b, 1 - m$eaf.b), type = "cc",
             s = if (af == "Nielsen") 60620 / (60620 + 970216) else 67783 / (67783 + 241269),
             N = if (af == "Nielsen") 60620 + 970216 else 67783 + 241269)
  r <- coloc.abf(d1, d2, p12 = 1e-5)
  data.table(region = region, af = af, nsnp = nrow(m),
             H0 = r$summary["PP.H0.abf"], H1 = r$summary["PP.H1.abf"],
             H2 = r$summary["PP.H2.abf"], H3 = r$summary["PP.H3.abf"],
             H4 = r$summary["PP.H4.abf"])
}

out <- rbindlist(list(
  full_abf("CYP1A1_CYP1A2", "Nielsen"),
  full_abf("AHR", "Nielsen"),
  full_abf("FTO", "Nielsen"),
  full_abf("FTO", "FinnGenR13")))
fwrite(out, file.path(DIR, "x1_abf_fullset.tsv"), sep = "\t")
print(out)

cat("\n-- expected from Supplement S8/S13 --\n")
cat("CYP1A1_CYP1A2 1160 H1=0.957 H4=0.005\nAHR 1702 H1=0.931 H4=0.008\nFTO Nielsen 1738 H4=0.894\nFTO R13 1675 H4=0.906\n")
