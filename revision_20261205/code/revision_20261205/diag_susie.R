#!/usr/bin/env Rscript
# Diagnostic: is coloc.susie really running, and why 0 credible sets?
DIR <- "C:/a3work/x1_final"
src <- readLines(file.path(DIR, "x1_coloc_local.R"))
cut <- grep("^res <- list\\(\\)", src) - 1L
eval(parse(text = src[1:cut]), envir = globalenv())

cat("coloc version:", as.character(packageVersion("coloc")), "\n")
cat("susieR version:", as.character(packageVersion("susieR")), "\n\n")

probe <- function(region, af) {
  a <- read_coffee(region)
  b <- if (af == "Nielsen") read_af_nielsen(region) else read_af_r13()
  m <- harmonise(a, b)
  m <- m[is.finite(beta.a) & is.finite(se.a) & is.finite(beta.b) & is.finite(se.b) &
           is.finite(eaf.a) & is.finite(eaf.b) & se.a > 0 & se.b > 0]
  li <- read_bed_ld(m$SNP); ld <- li$LD
  m <- merge(m, li$alleles, by = "SNP"); m <- m[match(rownames(ld), m$SNP)]
  pal <- (m$ea.a == "A" & m$nea.a == "T") | (m$ea.a == "T" & m$nea.a == "A") |
         (m$ea.a == "C" & m$nea.a == "G") | (m$ea.a == "G" & m$nea.a == "C")
  m <- m[!pal]; ld <- ld[m$SNP, m$SNP]
  sgn <- ifelse((m$ea.a == m$A2 & m$nea.a == m$A1) |
                  (m$ea.a == comp[m$A2] & m$nea.a == comp[m$A1]), 1,
         ifelse((m$ea.a == m$A1 & m$nea.a == m$A2) |
                  (m$ea.a == comp[m$A1] & m$nea.a == comp[m$A2]), -1, NA_real_))
  ok <- !is.na(sgn); m <- m[ok]; sgn <- sgn[ok]; ld <- ld[m$SNP, m$SNP]
  m$beta.a <- m$beta.a * sgn; m$beta.b <- m$beta.b * sgn

  d1 <- list(snp = m$SNP, beta = m$beta.a, varbeta = m$se.a^2,
             MAF = pmin(m$eaf.a, 1 - m$eaf.a), type = "quant", sdY = 1, N = 428860, LD = ld)
  d2 <- list(snp = m$SNP, beta = m$beta.b, varbeta = m$se.b^2,
             MAF = pmin(m$eaf.b, 1 - m$eaf.b), type = "cc",
             s = if (af == "Nielsen") 60620 / (60620 + 970216) else 67783 / (67783 + 241269),
             N = if (af == "Nielsen") 60620 + 970216 else 67783 + 241269, LD = ld)

  cat("=== ", region, " / ", af, "  nsnp=", nrow(m), "\n", sep = "")
  s1 <- tryCatch(susie_rss(z = m$beta.a / m$se.a, R = ld, n = 428860, L = 10),
                 error = function(e) { cat("  susie a error: ", conditionMessage(e), "\n"); NULL })
  s2 <- tryCatch(susie_rss(z = m$beta.b / m$se.b, R = ld,
                           n = if (af == "Nielsen") 1030836 else 309052, L = 10),
                 error = function(e) { cat("  susie b error: ", conditionMessage(e), "\n"); NULL })
  if (!is.null(s1)) cat("  a: cs=", length(s1$sets$cs), " pip_max=", round(max(s1$pip), 3), "\n", sep = "")
  if (!is.null(s2)) cat("  b: cs=", length(s2$sets$cs), " pip_max=", round(max(s2$pip), 3), "\n", sep = "")
  s <- tryCatch(coloc.susie(d1, d2), error = function(e) { cat("  coloc.susie error: ", conditionMessage(e), "\n"); NULL })
  if (!is.null(s)) {
    cat("  summarised:", isTRUE(s$summary$nsnps[1] > 0), "\n")
    print(s$summary)
  }
  cat("\n")
}

probe("FTO", "Nielsen")
probe("AHR", "Nielsen")
