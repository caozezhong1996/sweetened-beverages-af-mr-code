"""Extract the three 500-kb BMI windows from the Yengo 2018 file into plain TSVs,
so the R side does not need zcat (not available to fread's shell on Windows).
"""
import gzip, os, sys

BMI = r"C:\a3work\bmi_af\yengo2018_bmi.txt.gz"
OUT = r"C:\a3work\bmi_af"

WINDOWS = {
    "FTO": (16, 53800954),
    "CYP1A1_CYP1A2": (15, 75027880),
    "AHR": (7, 17284577),
}
HALF = 500000

with gzip.open(BMI, "rt", encoding="utf8", errors="replace") as fh:
    header = fh.readline().rstrip("\n").split("\t")
    print("header:", header)
    i_chr = header.index("CHR")
    i_pos = header.index("POS")
    i_snp = header.index("SNP")
    ncol = len(header)
    writers = {}
    counts = {k: 0 for k in WINDOWS}
    for k, (c, centre) in WINDOWS.items():
        lo, hi = centre - HALF, centre + HALF
        path = os.path.join(OUT, f"bmi_{k}.tsv")
        writers[k] = (open(path, "w", encoding="utf8", newline=""),
                      f"{c}\t{lo}\t{hi}")
        writers[k][0].write("\t".join(header) + "\n")
    for line in fh:
        p = line.rstrip("\n").split("\t")
        if len(p) < ncol:
            continue
        try:
            c = int(p[i_chr]); pos = int(p[i_pos])
        except ValueError:
            continue
        for k, (wc, centre) in WINDOWS.items():
            lo, hi = centre - HALF, centre + HALF
            if c == wc and lo <= pos <= hi:
                writers[k][0].write(line if line.endswith("\n") else line + "\n")
                counts[k] += 1
                break
    for k, (fh2, _) in writers.items():
        fh2.close()

for k, v in counts.items():
    print(f"  {k:14s} {v} variants -> bmi_{k}.tsv")
