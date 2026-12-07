# Release title

v6.3 — Revision-stage analyses, dual-estimator reporting and rebuilt Figure 2

# Tag

v6.3

# Release notes

Revision-stage archive for the JAHA manuscript, released 7 December 2026.

This release includes:

- Yuan 2025 reported under both estimators. The point estimate is OR 1.32; the multiplicative random-effects interval is 0.99-1.76 (P=0.055) because between-instrument heterogeneity is extreme (Cochran Q=263.3, df=31, P=1.2e-38; I2 88.2%), which inflates the standard error 2.91-fold. Under fixed effects the same instruments give OR 1.32 (1.20-1.46; P=2.2e-08). Per-variant data show the released Yuan file is not rescaled (raw-to-harmonized effect ratio 1.000; per-variant correlation with Nielsen 2018 0.861), so the wider interval is heterogeneity rather than measurement scale (Table S34).
- Body-mass-index to atrial-fibrillation colocalization at the three coffee-instrument loci, using Yengo et al. 2018 (GCST006900, GRCh37, about 700,000 European individuals). At FTO the BMI-AF posterior supports a shared causal variant in all three larger panels (PP.H4 0.891, 0.862 and 0.918); at CYP1A1-CYP1A2 and AHR it is absent (PP.H4 0.010 and 0.013). Because the coffee instrument at FTO is rs1421085, the variant shared by coffee intake and AF is the adiposity variant (Table S35). coloc.susie did not converge on the BMI-AF data and is not reported.
- Yuan 2025 colocalization added to the coffee-AF analysis: FTO PP.H4 0.968 (coloc.abf), 0.928 (coloc.susie); CYP1A1-CYP1A2 PP.H1 0.936, PP.H4 0.029; AHR PP.H1 0.808, PP.H4 0.009.
- Genome build asserted for every window-based operation: UK Biobank exposure files and Nielsen 2018 are GRCh37, FinnGen R13 and Yuan 2025 are GRCh38; variant pairing and LD lookup are by rs_id with strand-aware allele alignment.
- Four supplement tables promoted to the main text: Table 4 (cohort-level sample-overlap map), Table 5 (Yuan 2025 all estimators), Table 6 (default-prior colocalization posteriors) and Table 7 (adiposity-locus sensitivity, coffee rows). Supplement numbers S26 and S28 are now vacant because those tables moved to the main text.
- Figure 2 rebuilt from scratch with a numeric OR (95% CI) column beside every estimate, in a 2 x 3 panel arrangement. All 51 printed estimates were verified cell by cell against main-text Table 2, supplement Table S2 and Table S25 by an independent re-parse.
- The manuscript now states that the author-defined consistency criteria have never been validated, that no correction was applied across the colocalization tests, and that the colocalization criterion is not met at FTO.
- The submission documents cite the concept DOI 10.5281/zenodo.22099675 only, so no document needs a DOI update when a new version is released.
- All 62 references verified against PubMed and, where PubMed does not index the journal, Crossref.

Counts: abstract 242 words, main text 8,767 words, 14,594 total; 32 manuscript pages, 39 Supplement pages; 62 references, all cited.

The BBJ result remains IVW OR 2.259 (95% CI 1.084-4.709), P=0.030, Cochran Q=41.635, df=27, Q P=0.036, with the reproducible 28-SNP chain.

---

# Release title

v6.2.1 — Final three-round-verified JAHA submission archive

# Tag

v6.2.1

# Release notes

Final pre-submission archive for the JAHA manuscript, released 1 December 2026.

This release includes:

- Resolution of the BBJ 32/28-SNP provenance conflict. The reproducible 28-SNP chain derived from the current Nielsen 34-SNP reference instrument list is now used throughout: IVW OR 2.259 (95% CI 1.084-4.709), P=0.030, Cochran Q=41.635, df=27, Q P=0.036. The four extra historical variants were not present in the current reference instrument input and are not retained.
- Fixed-seed BBJ bootstrap recomputation (seed 20260101) for weighted median and weighted mode. Results are weighted median OR 1.91 (0.83-4.40), P=0.126, and weighted mode OR 2.07 (0.91-4.69), P=0.092; the reproducibility script and full R output are included in `code/current/`.
- Synchronized BBJ numbers in the manuscript, Table S2, Table S31, hidden metadata carriers, MANIFEST and the final verification record.
- Final language and logic pass: author-defined causal and consistency criteria, revision-stage exploratory colocalization framing, bounded tea MR-Egger interpretation, corrected Table 2 meta-analysis P value, synchronized abstract and STROBE-MR word counts, and consistent Highlights and cover-letter language.
- Final Supplement pagination: Figure S1 caption and image are on the same page; the complete Supplement PDF contains 34 pages. Five source figure PNGs and the Graphical Abstract were checked at their validated dimensions.
- Current analysis code, harmonized per-variant data, result tables, submission documents, verification outputs, CHANGELOG and MANIFEST.csv.

The overall Yuan coffee estimate remains OR 1.32 (0.99-1.76), P=0.055. Other primary MR estimates, 61 bibliographic references, Highlights, all five figures and existing row no-split properties are unchanged.

Final Word-native counts: 243-word abstract, 174-word Clinical Perspective including headings, 7,686 words from Introduction through Conclusions and 12,449 total words. Fresh renders contain 29 manuscript pages and 34 Supplement pages.

Validation: independent full-precision statistical recalculation; fixed-seed R recomputation; Word-native statistics; independent Python and Node.js ZIP/CRC/SHA-256/OOXML verification; fresh rendering and page-image review; three full pre-submission verification rounds with no blocking findings. The archive contains 406 entries and 405 MANIFEST rows with no mismatches.

The complete final archive is attached to this release as `sweetened-beverages-af-mr-code-v6.2.1.zip`.

Size: 22,263,884 bytes.
SHA-256: `a9665f0a8bd42f5da9e8ae6407a5447d9d811e86a70af48ee46136efeb24649a`.

Concept DOI: https://doi.org/10.5281/zenodo.22099675
