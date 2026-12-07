"""Definitive fixed-effect vs multiplicative random-effects IVW numbers for the
coffee instruments in the three European panels, plus the Nielsen+FinnGen
meta-analysis, for the dual-reporting rewrite.
"""
import docx, math
from collections import defaultdict

SP = r"C:\Users\64915\Desktop\JAHA投稿包_修正版_20261205\Supplement.docx"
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


def chi2_sf(x, df):
    if x <= 0:
        return 1.0
    z = ((x / df) ** (1 / 3) - (1 - 2 / (9 * df))) / math.sqrt(2 / (9 * df))
    return 0.5 * math.erfc(z / math.sqrt(2))


def p2(b, se):
    z = abs(b) / se
    return 2 * 0.5 * math.erfc(z / math.sqrt(2))


def or_ci(b, se):
    return math.exp(b), math.exp(b - 1.96 * se), math.exp(b + 1.96 * se)


out = {}
print(f"{'panel':14s} {'n':>3} {'method':6s} {'b':>8} {'SE':>7} {'OR':>6} {'95% CI':>16} "
      f"{'P':>10} {'Q':>7} {'Q P':>10} {'I2%':>6}")
for src in ("Nielsen 2018", "FinnGen R13", "Yuan 2025"):
    rs = by[src]
    n = len(rs)
    w = [1.0 / (r["se_out"] / r["b_exp"]) ** 2 for r in rs]
    b = [r["b_out"] / r["b_exp"] for r in rs]
    fe_b = sum(w[i] * b[i] for i in range(n)) / sum(w)
    fe_se = math.sqrt(1.0 / sum(w))
    Q = sum(w[i] * (b[i] - fe_b) ** 2 for i in range(n))
    df = n - 1
    qp = chi2_sf(Q, df)
    I2 = max(0.0, (Q - df) / Q) * 100
    k = math.sqrt(Q / df)
    re_b, re_se = fe_b, fe_se * k
    out[src] = dict(n=n, fe=(fe_b, fe_se), re=(re_b, re_se), Q=Q, df=df, qp=qp, I2=I2, k=k)
    for name, (bb, ss) in (("FE", (fe_b, fe_se)), ("RE", (re_b, re_se))):
        o, lo, hi = or_ci(bb, ss)
        print(f"{src:14s} {n:>3} {name:6s} {bb:>8.4f} {ss:>7.4f} {o:>6.3f} "
              f"{f'{lo:.2f}-{hi:.2f}':>16} {p2(bb, ss):>10.2e} "
              f"{(Q if name == 'FE' else 0):>7.1f} {(qp if name == 'FE' else 0):>10.2e} "
              f"{(I2 if name == 'FE' else 0):>6.1f}")

# fixed-effect meta-analysis of the two RE estimates (as the manuscript does)
def meta(ests):
    w = [1 / s ** 2 for _, s in ests]
    b = sum(wi * bi for wi, (bi, _) in zip(w, ests)) / sum(w)
    se = math.sqrt(1 / sum(w))
    return b, se


print()
for label, get in (("RE estimates", lambda s: out[s]["re"]),
                   ("FE estimates", lambda s: out[s]["fe"])):
    b, se = meta([get("Nielsen 2018"), get("FinnGen R13")])
    o, lo, hi = or_ci(b, se)
    print(f"Nielsen+FinnGen fixed-effect meta of {label}: OR {o:.2f} ({lo:.2f}-{hi:.2f}), "
          f"P = {p2(b, se):.3g}")

print()
print("=== 稿件现有报告值 ===")
print("Nielsen 2018 : OR 1.26 (1.02-1.57)  P = 0.036")
print("FinnGen R13  : OR 1.58 (1.09-2.29)  P = 0.016")
print("Yuan 2025    : OR 1.32 (0.99-1.76)  P = 0.055   [Q P = 1.2e-38]")
print("EUR meta     : OR 1.34 (1.11-1.62)  P = 0.002")
print()
print("Yuan heterogeneity: Q = %.1f, df = %d, Q P = %.2e, I2 = %.1f%%, SE inflation = %.3f"
      % (out["Yuan 2025"]["Q"], out["Yuan 2025"]["df"], out["Yuan 2025"]["qp"],
         out["Yuan 2025"]["I2"], out["Yuan 2025"]["k"]))
print("Nielsen I2 = %.1f%% (inflation %.3f); FinnGen I2 = %.1f%% (inflation %.3f)"
      % (out["Nielsen 2018"]["I2"], out["Nielsen 2018"]["k"],
         out["FinnGen R13"]["I2"], out["FinnGen R13"]["k"]))
