"""P1-1: Yuan 2025 precision anomaly.

Reviewer request (M2): compare the per-variant SE and effect-size distributions
of the coffee instruments across the three European panels, and state the
effect-size unit of GCST90624413 and whether it was rescaled.

Sources:
  * Table S30 in the supplement (per-variant harmonized data, 405 rows)
  * the released GCST90624413 file on disk (raw Yuan summary statistics)
"""
import docx, gzip, os, statistics as st
from collections import defaultdict

SP = r"C:\Users\64915\Desktop\JAHA投稿包_修正版_20261205\Supplement.docx"
YUAN = (r"C:\Users\64915\Documents\kimi\workspace\奶茶房颤MR_迁移包_20260822"
        r"\06_升级分析_v4\downloads\yuan2025\GCST90624413.tsv.gz")

# ---------------------------------------------------------------- Table S30
d = docx.Document(SP)
tbl = None
for t in d.tables:
    hdr = [c.text.strip() for c in t.rows[0].cells]
    if "beta_outcome" in hdr:
        tbl = (t, hdr)
        break
assert tbl is not None
t, hdr = tbl
ix = {h: i for i, h in enumerate(hdr)}
print("S30 columns:", hdr)

rows = []
for r in t.rows[1:]:
    v = [c.text.strip() for c in r.cells]
    if v[0] != "Coffee intake":
        continue
    rows.append({
        "src": v[ix["Outcome source"]],
        "snp": v[ix["SNP"]],
        "eaf": float(v[ix["EAF"]]),
        "b_exp": float(v[ix["beta_exposure"]]),
        "se_exp": float(v[ix["SE_exposure"]]),
        "b_out": float(v[ix["beta_outcome"]]),
        "se_out": float(v[ix["SE_outcome"]]),
    })
print(f"coffee rows: {len(rows)}")

by = defaultdict(list)
for r in rows:
    by[r["src"]].append(r)

print("\n=== per-panel per-variant distributions (coffee instruments) ===")
print(f"{'panel':16s} {'n':>3} {'med b_out':>10} {'med SE_out':>11} {'med |z|':>8} "
      f"{'med b_exp':>10} {'med SE_exp':>11} {'mean F':>7}")
for src in ("Nielsen 2018", "FinnGen R13", "Yuan 2025"):
    rs = by[src]
    z = [abs(r["b_out"] / r["se_out"]) for r in rs]
    F = [(r["b_exp"] / r["se_exp"]) ** 2 for r in rs]
    print(f"{src:16s} {len(rs):>3} {st.median([r['b_out'] for r in rs]):>10.4f} "
          f"{st.median([r['se_out'] for r in rs]):>11.4f} {st.median(z):>8.3f} "
          f"{st.median([r['b_exp'] for r in rs]):>10.4f} "
          f"{st.median([r['se_exp'] for r in rs]):>11.4f} {sum(F)/len(F):>7.1f}")

# implied effective sample size for the outcome, using the exposure EAF as a
# proxy for the outcome EAF:  SE ~ 1/sqrt(2 p (1-p) N)
print("\n=== implied outcome effective N (SE = 1/sqrt(2p(1-p)N), p = exposure EAF) ===")
for src in ("Nielsen 2018", "FinnGen R13", "Yuan 2025"):
    rs = by[src]
    Ns = []
    for r in rs:
        p = min(r["eaf"], 1 - r["eaf"])
        if p <= 0 or r["se_out"] <= 0:
            continue
        Ns.append(1.0 / (2 * p * (1 - p) * r["se_out"] ** 2))
    Ns.sort()
    print(f"{src:16s} median N_eff {st.median(Ns):>12,.0f}   "
          f"IQR {Ns[len(Ns)//4]:>10,.0f} - {Ns[3*len(Ns)//4]:>10,.0f}")

# same SNP, three panels: is the effect scale comparable?
print("\n=== same instrument across panels (first 8 shared SNPs) ===")
common = set(r["snp"] for r in by["Nielsen 2018"]) & set(r["snp"] for r in by["Yuan 2025"])
print(f"shared Nielsen/Yuan instruments: {len(common)}")
m = {s: {} for s in ("Nielsen 2018", "FinnGen R13", "Yuan 2025")}
for r in rows:
    m[r["src"]][r["snp"]] = r
print(f"{'SNP':14s} {'b_Niel':>8} {'b_Finn':>8} {'b_Yuan':>8} "
      f"{'SE_Niel':>8} {'SE_Finn':>8} {'SE_Yuan':>8}")
for snp in sorted(common)[:8]:
    n, f, y = m["Nielsen 2018"][snp], m["FinnGen R13"].get(snp), m["Yuan 2025"][snp]
    fb = f"{f['b_out']:>8.4f}" if f else f"{'-':>8}"
    fs = f"{f['se_out']:>8.4f}" if f else f"{'-':>8}"
    print(f"{snp:14s} {n['b_out']:>8.4f} {fb} {y['b_out']:>8.4f} "
          f"{n['se_out']:>8.4f} {fs} {y['se_out']:>8.4f}")

# correlation of effect sizes across panels
import math


def corr(a, b):
    n = len(a)
    ma, mb = sum(a) / n, sum(b) / n
    num = sum((x - ma) * (y - mb) for x, y in zip(a, b))
    da = math.sqrt(sum((x - ma) ** 2 for x in a))
    db = math.sqrt(sum((y - mb) ** 2 for y in b))
    return num / (da * db) if da and db else float("nan")


snps = sorted(common)
for p, q in (("Nielsen 2018", "Yuan 2025"), ("Nielsen 2018", "FinnGen R13")):
    a = [m[p][s]["b_out"] for s in snps if s in m[p]]
    b = [m[q][s]["b_out"] for s in snps if s in m[q] and s in m[p]]
    a = [m[p][s]["b_out"] for s in snps if s in m[p] and s in m[q]]
    print(f"corr of per-variant beta_outcome, {p} vs {q}: {corr(a, b):.3f} (n={len(a)})")

# ---------------------------------------------------------------- Yuan raw file
print("\n=== raw GCST90624413 file ===")
with gzip.open(YUAN, "rt", encoding="utf8", errors="replace") as fh:
    head = fh.readline().rstrip("\n")
    cols = head.split("\t")
    print("columns:", cols)
    keep = {s for s in snps}
    found = []
    for line in fh:
        parts = line.rstrip("\n").split("\t")
        if len(parts) < 2:
            continue
        if parts[0] in keep or (len(parts) > 1 and parts[1] in keep):
            found.append(parts)
print(f"instrument rows found in raw file: {len(found)}")
if found:
    print("first row:", dict(zip(cols, found[0])))
