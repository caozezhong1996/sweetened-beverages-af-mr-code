# Current JAHA submission archive

The complete final reviewed archive for the current manuscript is the v6.2.1 release asset:

**`sweetened-beverages-af-mr-code-v6.2.1.zip`**

It is attached to the [v6.2.1 release](https://github.com/caozezhong1996/sweetened-beverages-af-mr-code/releases/tag/v6.2.1), not stored as a repository blob.

This archive contains:

- Current analysis, figure-generation and targeted-revision source code.
- Harmonized per-variant data, including all seven Yuan exposure files.
- Final JAHA manuscript, supplement, cover letter, highlights and complete Supplement PDF.
- Main and supplementary figures, including the Graphical Abstract.
- Result tables, verification outputs, README, CHANGELOG and MANIFEST.csv with file sizes and SHA-256 hashes.

Version 6.2.1 is the final pre-submission closure after v6.2.0. It resolves the BBJ 32/28-SNP provenance conflict by adopting the reproducible 28-SNP chain derived from the current Nielsen 34-SNP instrument list. The BBJ result is IVW OR 2.259 (95% CI 1.084-4.709), P=0.030, Cochran Q=41.635, df=27, Q P=0.036. Weighted-median and weighted-mode bootstrap results were regenerated with fixed seed 20260101 and synchronized into the manuscript and Table S2. Table S31 now shows the 28 retained coffee instruments consistently.

The release also applies the final language and logic pass: author-defined causal and consistency criteria, revision-stage exploratory colocalization language, a bounded interpretation of the tea MR-Egger intercept, corrected Table 2 meta-analysis P value, and synchronized word-count and figure-caption metadata. The primary Yuan coffee estimate, all other prespecified MR estimates, 61 references, five figures and existing row no-split properties remain unchanged.

Final Word-native counts are a 243-word abstract, a 174-word Clinical Perspective including headings, 7,686 words from Introduction through Conclusions and 12,449 total words. Fresh renders contain 29 manuscript pages and 34 Supplement pages; Figure S1 caption and image are on the same Supplement page.

The archive contains 406 file entries and 405 MANIFEST rows. Statistical recalculation, independent Python and Node.js ZIP/OOXML inspection, Word-native statistics, fixed-seed R recomputation, fresh rendering, CRC, byte counts and SHA-256 hashes were checked with independent implementations. Three full pre-submission verification rounds found no blocking issues.

Archive size: 22,263,884 bytes.
Archive SHA-256: `a9665f0a8bd42f5da9e8ae6407a5447d9d811e86a70af48ee46136efeb24649a`.
