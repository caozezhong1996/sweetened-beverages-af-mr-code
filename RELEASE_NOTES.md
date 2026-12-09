# Release title

v6.3.1 — Open-science-corrected JAHA submission archive

# Tag

v6.3.1

# Release notes

Open-science-corrected final pre-submission archive for the JAHA manuscript, released 9 December 2026. This release supersedes v6.3.

This release includes:

- The Data Availability Statement moved from Declarations to the beginning of Methods, in line with the AHA Journals Publishing Guide for Original Research.
- A corrected availability claim: the complete reproducibility archive, including analysis code, harmonized per-variant data, result tables, submission documents and the MANIFEST, is the GitHub Release v6.3.1 asset. Zenodo provides the persistent source-code archive through concept DOI 10.5281/zenodo.22099675.
- The corresponding author is named as responsible for maintaining the availability of the archived materials.
- The title page, Methods, Cover Letter, Supplement and STROBE-MR were synchronized. The STROBE-MR abstract count was corrected from 245 to 244 words.
- The Cover Letter discloses the public GitHub Release v6.3.1 archive under the journal's prior-publication policy and states that it is not peer reviewed.
- Historical October 2026 exports under `data/derived/nmr/` are retained for provenance and now carry an explicit notice that they are not current submission files.
- No statistical result, figure, table value, reference or scientific conclusion changed from v6.3.

Final Word-native counts: 244-word abstract, 8,828 words from Introduction through Conclusions and 14,696 total words. Fresh Word renders contain 33 manuscript pages, 37 Supplement pages and a two-page Cover Letter; all 62 references are cited.

The complete archive is attached as `sweetened-beverages-af-mr-code-v6.3.1.zip`: 444 entries, 443 MANIFEST rows and nine submission files. The submission files are byte-identical to the final audited submission package.

Size: 27,636,890 bytes.
SHA-256: `95be3b795686b66868eb1b680310a7256ce44a91d20b1bf59f73aaf3d3080eb9`.

Concept DOI: https://doi.org/10.5281/zenodo.22099675

---

# Release title

v6.3 — Revised JAHA submission with adiposity-linked locus analyses

# Tag

v6.3

# Release notes

Final revised pre-submission archive for the JAHA manuscript, released 9 December 2026.

This release includes:

- A final lead supported directly by the locus-level data: beverage instruments index adiposity-linked variation. At FTO, the coffee instrument is rs1421085; BMI-AF colocalization supports a shared causal variant in all three larger panels (PP.H4 0.891, 0.862 and 0.918). Coffee-AF colocalization in the UK Biobank-free Yuan 2025 panel gives PP.H4 0.968 with coloc.abf and 0.928 with coloc.susie. The manuscript does not claim that adiposity explains the entire coffee-AF signal.
- Yuan 2025 reported under both estimators. The point estimate is OR 1.32; the multiplicative random-effects interval is 0.99-1.76 (P=0.055) because between-instrument heterogeneity is extreme (Cochran Q=263.3, df=31, P=1.2e-38; I2 88.2%), which inflates the standard error 2.91-fold. Under fixed effects the same instruments give OR 1.32 (1.20-1.46; P=2.2e-08). Per-variant data show that the released Yuan file is not rescaled (raw-to-harmonized effect ratio 1.000; per-variant correlation with Nielsen 2018 0.861), so the wider interval reflects heterogeneity rather than measurement scale (Table S34).
- BMI-AF colocalization at the three coffee-instrument loci using Yengo et al. 2018 (GCST006900, GRCh37, about 700,000 European individuals). At CYP1A1-CYP1A2 and AHR, BMI-AF colocalization is absent (PP.H4 0.010 and 0.013). coloc.susie did not converge on the BMI-AF data and is not reported (Table S35).
- Genome build asserted for every window-based operation: UK Biobank exposure files and Nielsen 2018 are GRCh37; FinnGen R13 and Yuan 2025 are GRCh38. Variant pairing and LD lookup use rs_id with strand-aware allele alignment.
- Four supplement tables promoted to the main text: Table 4 (cohort-level sample-overlap map), Table 5 (Yuan 2025 all estimators), Table 6 (default-prior colocalization posteriors) and Table 7 (adiposity-locus sensitivity, coffee rows). Table 8 now separates the designated primary test, conditional analyses, post hoc analyses and multiplicity families. Supplement numbers S26 and S28 remain vacant because those tables moved to the main text.
- Final review and structure closure: the named milk-tea framing was removed while the generalized component-proxy argument was retained; the remaining M5(a), M7, M9 and M10 gaps were closed; Statistical analysis was split into three subsections; STROBE-MR, the Supplement PDF and the cover letter were synchronized. The cover letter now also discloses the public GitHub Release v6.3 archive under the journal's prior-publication policy. The abstract uses "designated primary test" rather than contradicting the unregistered, retrospective analysis-plan description.
- Figure 2 rebuilt with a numeric OR (95% CI) column beside every estimate; all 51 printed estimates were verified against the tables. Figure 1 and the Graphical Abstract were regenerated for the final manuscript, and their generation scripts are archived. All five submission figures are RGB, 600 dpi and LZW-compressed TIFF.
- The manuscript states that the author-defined consistency criteria have never been validated, that no correction was applied across the colocalization tests, and that the colocalization criterion is not met at FTO. All 62 references were verified against PubMed and, where PubMed does not index the journal, Crossref.

Final Word-native counts: 244-word abstract, 8,706 words from Introduction through Conclusions and 14,676 total words. Fresh renders contain 33 manuscript pages and 37 Supplement pages; all 62 references are cited.

The BBJ result remains IVW OR 2.259 (95% CI 1.084-4.709), P=0.030, Cochran Q=41.635, df=27, Q P=0.036, with the reproducible 28-SNP chain.

The complete archive is attached as `sweetened-beverages-af-mr-code-v6.3.zip`: 441 entries, 440 MANIFEST rows and nine submission files. The submission files are byte-identical to the final audited submission package.

Size: 27,614,340 bytes.
SHA-256: `1e46bb686983ab50510d8e7064f0c1205489b9de904bf05c8c2310cf17eb8ca2`.

Concept DOI: https://doi.org/10.5281/zenodo.22099675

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
