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
