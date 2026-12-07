#!/usr/bin/env Rscript
# X1 sensitivity: p12 grid, hit LD, effect direction. Reuses pipeline from x1_coloc_local.R
DIR <- "C:/a3work/x1_final"
src <- readLines(file.path(DIR, "x1_coloc_local.R"))
eval(parse(text = src[1:(grep("^res <- list\\(\\)", src) - 1L)]), envir = globalenv())

build <- function(region, af) {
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
  list(m = m, ld = ld, d1 = d1, d2 = d2)
}

rows <- list()
for (tag in list(c("FTO", "Nielsen"), c("FTO", "FinnGenR13"))) {
  o <- build(tag[1], tag[2])
  for (p12 in c(1e-6, 1e-5, 1e-4)) {
    r <- coloc.abf(o$d1, o$d2, p12 = p12)
    rows[[length(rows) + 1]] <- data.table(region = tag[1], af = tag[2], p12 = p12,
      H4 = r$summary["PP.H4.abf"], H3 = r$summary["PP.H3.abf"], H2 = r$summary["PP.H2.abf"])
  }
  m <- o$m
  top1 <- m[which.min(pnorm(-abs(beta.a / se.a)))]
  top2 <- m[which.min(pnorm(-abs(beta.b / se.b)))]
  cat("\n## ", tag[1], "/", tag[2], "\n", sep = "")
  cat(sprintf("coffee top: %s  beta=%+.5f se=%.5f P=%.3e ea=%s\n",
              top1$SNP, top1$beta.a, top1$se.a, 2 * pnorm(-abs(top1$beta.a / top1$se.a)), top1$A2))
  cat(sprintf("AF     top: %s  beta=%+.5f se=%.5f P=%.3e\n",
              top2$SNP, top2$beta.b, top2$se.b, 2 * pnorm(-abs(top2$beta.b / top2$se.b))))
  cat(sprintf("coffee beta at AF-top SNP %s = %+.5f (P=%.3e)\n", top2$SNP,
              m[SNP == top2$SNP]$beta.a, 2 * pnorm(-abs(m[SNP == top2$SNP]$beta.a / m[SNP == top2$SNP]$se.a))))
  cat(sprintf("AF beta at coffee-top SNP %s = %+.5f (P=%.3e)\n", top1$SNP,
              m[SNP == top1$SNP]$beta.b, 2 * pnorm(-abs(m[SNP == top1$SNP]$beta.b / m[SNP == top1$SNP]$se.b))))
  both <- intersect(c(top1$SNP, top2$SNP), rownames(o$ld))
  if (length(both) == 2) cat(sprintf("LD(%s,%s) = %.4f\n", both[1], both[2], o$ld[both[1], both[2]]))
  cat(sprintf("max|LD| among top-10 coffee SNPs = %.3f\n",
              max(abs(o$ld[names(sort(o$m$beta.a / abs(o$m$se.a), decreasing = TRUE))[1:10],
                           names(sort(o$m$beta.a / abs(o$m$se.a), decreasing = TRUE))[1:10]]), na.rm = TRUE)))
}
sens <- rbindlist(rows)
fwrite(sens, file.path(DIR, "x1_sensitivity_p12.tsv"), sep = "\t")
cat("\n"); print(sens)
