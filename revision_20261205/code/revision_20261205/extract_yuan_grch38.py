"""Re-extract the Yuan windows using the Yuan file's own coordinates (GRCh38),
and record the genome build of every colocalization input.
"""
import gzip, os, csv

YUAN = (r"C:\Users\64915\Documents\kimi\workspace\奶茶房颤MR_迁移包_20260822"
        r"\06_升级分析_v4\downloads\yuan2025\GCST90624413.tsv.gz")
X1 = r"C:\a3work\x1_final"
OUT = r"C:\a3work\rev1206"

LEADS = {"AHR": ("rs4410790", 7), "CYP1A1-CYP1A2": ("rs2472297", 15), "FTO": ("rs1421085", 16)}
COFFEE = {"AHR": "AHR_coffee.tsv", "CYP1A1-CYP1A2": "CYP1A1-CYP1A2_coffee.tsv",
          "FTO": "coloc_FTO_coffee_region_v42.csv"}
OUTCOME = {"AHR": "AHR_Nielsen.tsv", "CYP1A1-CYP1A2": "CYP1A1-CYP1A2_Nielsen.tsv",
           "FTO": "coloc_FTO_Nielsen_region_v45.tsv"}
R13 = {"FTO": "coloc_FTO_R13_raw_v42.tsv"}


def pos_of(path, rsid):
    sep = "," if path.endswith(".csv") else "\t"
    with open(path, encoding="utf8") as fh:
        for row in csv.DictReader(fh, delimiter=sep):
            if row["rsid"] == rsid:
                return int(row["position"])
    return None


print("=== genome build of each input (lead-SNP position) ===")
print(f"{'locus':14s} {'lead':12s} {'coffee':>12} {'Nielsen':>12} {'FinnGen R13':>12} {'Yuan':>12}")
yuan_pos = {}
with gzip.open(YUAN, "rt", encoding="utf8", errors="replace") as fh:
    cols = fh.readline().rstrip("\n").split("\t")
    i_rs, i_pos, i_chr = cols.index("rs_id"), cols.index("base_pair_location"), cols.index("chromosome")
    want = {v[0] for v in LEADS.values()}
    for line in fh:
        p = line.rstrip("\n").split("\t")
        if len(p) > i_rs and p[i_rs] in want:
            yuan_pos[p[i_rs]] = (int(p[i_chr]), int(p[i_pos]))

for region, (lead, chrom) in LEADS.items():
    c = pos_of(os.path.join(X1, COFFEE[region]), lead)
    n = pos_of(os.path.join(X1, OUTCOME[region]), lead)
    r = pos_of(os.path.join(X1, R13[region]), lead) if region in R13 else None
    y = yuan_pos.get(lead, (None, None))[1]
    print(f"{region:14s} {lead:12s} {c:>12,} {n:>12,} "
          f"{(f'{r:,}' if r else '-'):>12} {(f'{y:,}' if y else '-'):>12}")

print("\ncoffee and Nielsen share coordinates -> both GRCh37.")
print("Yuan differs by the GRCh37->GRCh38 shift -> Yuan is GRCh38.")

print("\n=== re-extracting Yuan windows on its own coordinates ===")
for region, (lead, chrom) in LEADS.items():
    _, centre = yuan_pos[lead]
    lo, hi = centre - 500_000, centre + 500_000
    out = os.path.join(OUT, f"{region}_Yuan.tsv")
    n = 0
    with gzip.open(YUAN, "rt", encoding="utf8", errors="replace") as fh, \
         open(out, "w", encoding="utf8", newline="") as oh:
        cols = fh.readline().rstrip("\n").split("\t")
        oh.write("\t".join(["id", "trait", "chr", "position", "rsid", "ea", "nea", "eaf",
                            "beta", "se", "p", "n"]) + "\n")
        i_chr, i_pos = cols.index("chromosome"), cols.index("base_pair_location")
        for line in fh:
            p = line.rstrip("\n").split("\t")
            if len(p) <= i_pos:
                continue
            try:
                c, pos = int(p[i_chr]), int(p[i_pos])
            except ValueError:
                continue
            if c != chrom or not (lo <= pos <= hi):
                continue
            d = dict(zip(cols, p))
            oh.write("\t".join([
                "GCST90624413", "Atrial fibrillation", d["chromosome"],
                d["base_pair_location"], d["rs_id"], d["effect_allele"],
                d["other_allele"], d["effect_allele_frequency"], d["beta"],
                d["standard_error"], d["p_value"], d["n"]]) + "\n")
            n += 1
    print(f"  {region:14s} chr{chrom}:{lo:,}-{hi:,} (GRCh38)  ->  {n} variants")

# how much of the coffee window is recoverable in Yuan by rs_id?
print("\n=== overlap by rs_id (build-independent) ===")
for region in LEADS:
    sep = "," if COFFEE[region].endswith(".csv") else "\t"
    cf = set()
    with open(os.path.join(X1, COFFEE[region]), encoding="utf8") as fh:
        for row in csv.DictReader(fh, delimiter=sep):
            cf.add(row["rsid"])
    yf = set()
    with open(os.path.join(OUT, f"{region}_Yuan.tsv"), encoding="utf8") as fh:
        for row in csv.DictReader(fh, delimiter="\t"):
            yf.add(row["rsid"])
    inter = cf & yf
    print(f"  {region:14s} coffee {len(cf):>5}  yuan {len(yf):>6}  shared {len(inter):>5} "
          f"({len(inter)/len(cf)*100:.1f}% of coffee variants)")
