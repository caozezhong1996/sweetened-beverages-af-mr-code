"""P1-1 continued: why is the Yuan IVW standard error larger despite better
per-variant precision? Recompute fixed-effect and random-effects IVW, Cochran Q
and the heterogeneity-inflated SE from the Table S30 per-variant data, and
check the effect-size scale in the raw GCST90624413 file.
"""
import docx, gzip, math, statistics as st
from collections import defaultdict

SP = r"C:\Users\64915\Desktop\JAHA投稿包_修正版_20261205\Supplement.docx"
YUAN = (r"C:\Users\64915\Documents\kimi\workspace\奶茶房颤MR_迁移包_20260822"
        r"\06_升级分析_v4\downloads\yuan2025\GCST90624413.tsv.gz")

d = docx.Document(SP)
t = None
for tb in d.tables:
    hdr = [c.text.strip() for c in tb.rows[0].cells]
    if "beta_outcome" in hdr:
        t, hdr = tb, hdr
        break
ix = {h: i for i, h in enumerate(hdr)}
by = defaultdict(list)
for r in t.rows[1:]:
    v = [c.text.strip() for c in r.cells]
    if v[0] != "Coffee intake":
        continue
    by[v[ix["Outcome source"]]].append({
        "snp": v[ix["SNP"]],
        "b_exp": float(v[ix["beta_exposure"]]),
        "se_exp": float(v[ix["SE_exposure"]]),
        "b_out": float(v[ix["beta_outcome"]]),
        "se_out": float(v[ix["SE_outcome"]]),
    })

print("=== IVW recomputed from Table S30 per-variant data (coffee) ===")
print(f"{'panel':14s} {'n':>3} {'FE b':>8} {'FE SE':>7} {'FE P':>9} "
      f"{'RE b':>8} {'RE SE':>7} {'RE P':>9} {'Q':>8} {'Q P':>10} {'I2%':>6}")

res = {}
for src in ("Nielsen 2018", "FinnGen R13", "Yuan 2025"):
    rs = by[src]
    bx = [r["b_exp"] for r in rs]
    sx = [r["se_exp"] for r in rs]
    byy = [r["b_out"] for r in rs]
    sy = [r["se_out"] for r in rs]
    n = len(rs)
    # Wald ratios and their SEs (delta method, exposure SE small)
    w = [1.0 / (sy[i] / bx[i]) ** 2 for i in range(n)]
    b = [byy[i] / bx[i] for i in range(n)]
    fe_b = sum(w[i] * b[i] for i in range(n)) / sum(w)
    fe_se = math.sqrt(1.0 / sum(w))
    Q = sum(w[i] * (b[i] - fe_b) ** 2 for i in range(n))
    df = n - 1
    # Q p-value via chi-square survival (Wilson-Hilferty)
    if df > 0 and Q > 0:
        z = ((Q / df) ** (1 / 3) - (1 - 2 / (9 * df))) / math.sqrt(2 / (9 * df))
        qp = 0.5 * math.erfc(z / math.sqrt(2))
    else:
        qp = float("nan")
    I2 = max(0.0, (Q - df) / Q) * 100 if Q > 0 else 0.0
    # random effects: inflate by the between-instrument variance
    c = sum(w) - sum(w[i] ** 2 for i in range(n)) / sum(w)
    tau2 = max(0.0, (Q - df) / c) if c > 0 else 0.0
    w_re = [1.0 / (sy[i] / bx[i]) ** 2 + tau2 for i in range(n)]
    re_b = sum(w_re[i] * b[i] for i in range(n)) / sum(w_re)
    re_se = math.sqrt(1.0 / sum(w_re))
    res[src] = (fe_b, fe_se, re_b, re_se, Q, qp, I2, n)

    def pv(bb, ss):
        z = abs(bb) / ss
        return 2 * 0.5 * math.erfc(z / math.sqrt(2))

    print(f"{src:14s} {n:>3} {fe_b:>8.4f} {fe_se:>7.4f} {pv(fe_b, fe_se):>9.2e} "
          f"{re_b:>8.4f} {re_se:>7.4f} {pv(re_b, re_se):>9.2e} {Q:>8.1f} {qp:>10.2e} {I2:>6.1f}")

print("\n=== reported values in the manuscript for comparison ===")
print("Nielsen 2018 : OR 1.26 (1.02-1.57)  -> back-calculated SE 0.110, P = 0.036")
print("FinnGen R13  : OR 1.58 (1.09-2.29)  -> back-calculated SE 0.189, P = 0.016")
print("Yuan 2025    : OR 1.32 (0.99-1.76)  -> back-calculated SE 0.147, P = 0.055")
print("\nOR implied by the recomputation (random effects):")
for src, (feb, fes, reb, res_, Q, qp, I2, n) in res.items():
    print(f"  {src:14s} FE OR {math.exp(feb):.3f} ({math.exp(feb-1.96*fes):.3f}-{math.exp(feb+1.96*fes):.3f})"
          f"   RE OR {math.exp(reb):.3f} ({math.exp(reb-1.96*res_):.3f}-{math.exp(reb+1.96*res_):.3f})")

# ---------------------------------------------------------------- raw file
print("\n=== raw GCST90624413: effect-size scale check ===")
snps = {r["snp"] for r in by["Yuan 2025"]}
found = {}
with gzip.open(YUAN, "rt", encoding="utf8", errors="replace") as fh:
    cols = fh.readline().rstrip("\n").split("\t")
    i_rs = cols.index("rs_id")
    i_b = cols.index("beta")
    i_se = cols.index("standard_error")
    i_eaf = cols.index("effect_allele_frequency")
    i_n = cols.index("n")
    for line in fh:
        p = line.rstrip("\n").split("\t")
        if len(p) > i_rs and p[i_rs] in snps:
            found[p[i_rs]] = p
print(f"instrument rows found: {len(found)} / {len(snps)}")
if found:
    ns = [float(v[i_n]) for v in found.values() if v[i_n] not in ("NA", "")]
    print(f"n column: min {min(ns):,.0f}  median {st.median(ns):,.0f}  max {max(ns):,.0f}")
    print(f"{'SNP':14s} {'raw beta':>10} {'raw SE':>9} {'S30 beta':>10} {'S30 SE':>9} {'ratio b':>8}")
    m = {r["snp"]: r for r in by["Yuan 2025"]}
    for snp in sorted(found)[:10]:
        v = found[snp]
        try:
            rb, rse = float(v[i_b]), float(v[i_se])
        except ValueError:
            continue
        s30 = m[snp]
        ratio = rb / s30["b_out"] if s30["b_out"] else float("nan")
        print(f"{snp:14s} {rb:>10.5f} {rse:>9.5f} {s30['b_out']:>10.5f} {s30['se_out']:>9.5f} {ratio:>8.3f}")
    # scale factor summary
    ratios = []
    for snp, v in found.items():
        try:
            rb = float(v[i_b])
        except ValueError:
            continue
        s30 = m.get(snp)
        if s30 and s30["b_out"]:
            ratios.append(abs(rb / s30["b_out"]))
    if ratios:
        ratios.sort()
        print(f"\n|raw beta / S30 beta| : median {st.median(ratios):.3f}  "
              f"IQR {ratios[len(ratios)//4]:.3f}-{ratios[3*len(ratios)//4]:.3f}  "
              f"(1.0 = no rescaling, sign-only alignment)")
