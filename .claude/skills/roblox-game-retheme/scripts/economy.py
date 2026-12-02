#!/usr/bin/env python3
"""Mesures d'économie à partir de relevés faits en jouant.

  rate   : gain par seconde à partir de lectures horodatées d'un compteur
  curve  : formule d'une courbe de coût (linéaire, quadratique, géométrique, puissance, arrondi)
  mult   : les bonus se cumulent-ils en additif ou en multiplicatif ?
  milestones : écarts entre jalons original / clone

Exemples :
  python3 economy.py rate lectures.csv --resolution 0.01K
      CSV : t,valeur   (t en secondes ou HH:MM:SS ; valeur accepte 1.2K, 3,4M, 1 250)
  python3 economy.py curve couts.csv            CSV : niveau,cout
  python3 economy.py curve --values "50,58,66,76,87,100,115"   (niveaux 0..n)
  python3 economy.py mult --base 10 --a 15 --b 12 --ab 18
  python3 economy.py milestones jalons.csv      CSV : jalon,original_s,clone_s

Pur Python 3, aucune dépendance.
"""
import argparse
import csv
import math
import re
import sys

SUFFIX = {"": 1, "K": 1e3, "M": 1e6, "B": 1e9, "T": 1e12, "QA": 1e15, "QI": 1e18,
          "SX": 1e21, "SP": 1e24, "OC": 1e27, "NO": 1e30, "DC": 1e33}


def num(text):
    s = str(text).strip().replace(" ", "").replace("\xa0", "").replace(" ", "").replace("$", "")
    m = re.fullmatch(r"([-+]?\d+(?:[.,]\d+)?(?:e[-+]?\d+)?)([a-zA-Z]*)", s)
    if not m:
        raise ValueError(f"Nombre illisible : {text!r}")
    base = float(m.group(1).replace(",", "."))
    suf = m.group(2).upper()
    if suf not in SUFFIX:
        raise ValueError(f"Suffixe inconnu {suf!r} dans {text!r}")
    return base * SUFFIX[suf]


def secs(text):
    s = str(text).strip()
    if ":" in s:
        parts = [float(p) for p in s.split(":")]
        while len(parts) < 3:
            parts.insert(0, 0.0)
        h, mi, se = parts
        return h * 3600 + mi * 60 + se
    return float(s)


def read_pairs(path):
    with open(path, newline="", encoding="utf-8") as f:
        lines = [l for l in f if l.strip() and not l.lstrip().startswith("#")]
    rows = [r for r in csv.reader(lines) if r and any(c.strip() for c in r)]
    try:
        float(str(rows[0][0]).replace(":", "").replace(",", "."))
    except ValueError:
        rows = rows[1:]  # en-tête
    return rows


def linreg(xs, ys):
    n = len(xs)
    mx, my = sum(xs) / n, sum(ys) / n
    sxx = sum((x - mx) ** 2 for x in xs)
    if sxx == 0:
        raise ValueError("Toutes les abscisses sont identiques.")
    sxy = sum((x - mx) * (y - my) for x, y in zip(xs, ys))
    b = sxy / sxx
    a = my - b * mx
    ss_tot = sum((y - my) ** 2 for y in ys)
    ss_res = sum((y - (a + b * x)) ** 2 for x, y in zip(xs, ys))
    r2 = 1 - ss_res / ss_tot if ss_tot else 1.0
    return a, b, r2


def solve3(m, v):
    a = [row[:] + [vv] for row, vv in zip(m, v)]
    for i in range(3):
        p = max(range(i, 3), key=lambda r: abs(a[r][i]))
        a[i], a[p] = a[p], a[i]
        if abs(a[i][i]) < 1e-12:
            raise ValueError("Système singulier")
        for r in range(3):
            if r != i:
                f = a[r][i] / a[i][i]
                a[r] = [x - f * y for x, y in zip(a[r], a[i])]
    return [a[i][3] / a[i][i] for i in range(3)]


# ---------------------------------------------------------------- rate
def cmd_rate(args):
    rows = read_pairs(args.file)
    ts = [secs(r[0]) for r in rows]
    vs = [num(r[1]) for r in rows]
    t0 = ts[0]
    xs = [t - t0 for t in ts]
    a, b, r2 = linreg(xs, vs) if len(xs) > 1 else (vs[0], 0.0, 1.0)
    print(f"{len(xs)} lectures sur {xs[-1]:.0f} s")
    print(f"Gain moyen (régression) : {b:.4g} /s   ({b*60:.4g} /min)   R² = {r2:.4f}")
    print("\nFenêtres successives :")
    for i in range(1, len(xs)):
        dt = xs[i] - xs[i - 1]
        if dt > 0:
            print(f"  {xs[i-1]:>7.0f}s -> {xs[i]:>7.0f}s : {(vs[i]-vs[i-1])/dt:.4g} /s")
    if args.resolution:
        res = num(args.resolution)
        dv = vs[-1] - vs[0]
        if dv > 0:
            err = 2 * res / dv
            print(f"\nErreur relative due à l'affichage (±{res:g} à chaque lecture) : ±{100*err:.2f} %")
            need = 2 * res / (0.01 * b) if b > 0 else float("inf")
            print(f"Durée pour descendre sous ±1 % : ≥ {need:.0f} s")
    if r2 < 0.99 and len(xs) > 2:
        print("\nR² < 0,99 : gain irrégulier (achat pendant la mesure ? gain par paliers ? bonus temporaire ?).")


# ---------------------------------------------------------------- curve
def fit_models(ns, cs):
    out = []
    a, b, _ = linreg(ns, cs)
    out.append(("linéaire", lambda n, a=a, b=b: a + b * n, f"{a:.6g} + {b:.6g}*n"))
    if len(ns) >= 3:
        sx = [sum(n ** k for n in ns) for k in range(5)]
        sy = [sum(c * n ** k for n, c in zip(ns, cs)) for k in range(3)]
        m = [[sx[0], sx[1], sx[2]], [sx[1], sx[2], sx[3]], [sx[2], sx[3], sx[4]]]
        try:
            q0, q1, q2 = solve3(m, sy)
            out.append(("quadratique", lambda n, q0=q0, q1=q1, q2=q2: q0 + q1 * n + q2 * n * n,
                        f"{q0:.6g} + {q1:.6g}*n + {q2:.6g}*n^2"))
        except ValueError:
            pass
    if all(c > 0 for c in cs):
        la, lb, _ = linreg(ns, [math.log(c) for c in cs])
        g0, r = math.exp(la), math.exp(lb)
        out.append(("géométrique", lambda n, g0=g0, r=r: g0 * r ** n, f"{g0:.6g} * {r:.6g}^n"))
        if all(n >= 0 for n in ns):
            pa, pb, _ = linreg([math.log(n + 1) for n in ns], [math.log(c) for c in cs])
            k, p = math.exp(pa), pb
            out.append(("puissance", lambda n, k=k, p=p: k * (n + 1) ** p, f"{k:.6g} * (n+1)^{p:.6g}"))
    return out


ROUNDERS = (("floor", math.floor), ("round", lambda x: math.floor(x + 0.5)), ("ceil", math.ceil))


def lua_round(rname, expr):
    return {"floor": f"math.floor({expr})", "round": f"math.floor({expr} + 0.5)",
            "ceil": f"math.ceil({expr})"}[rname]


def snap(v):
    """Neutralise les erreurs flottantes (49.99999999 -> 50) avant arrondi."""
    return float(round(v)) if abs(v - round(v)) < 1e-7 else v


def nice_geometric(ns, cs, ratios):
    """Cherche base/croissance « rondes » (2-3 décimales) qui reproduisent exactement tous les points."""
    if not ratios:
        return None
    la, lb, _ = linreg(ns, [math.log(c) for c in cs])
    r_fit = math.exp(lb)
    med = sorted(ratios)[len(ratios) // 2]
    r_cands = {round(x, k) for x in (r_fit, med) for k in (2, 3)}
    r_cands |= {round(r_fit + d / 1000, 3) for d in range(-5, 6)}
    g_cands = {cs[0] / (r ** ns[0]) for r in r_cands} | {round(math.exp(la), k) for k in (0, 1, 2)}
    g_cands = {round(g, 2) for g in g_cands} | {round(g) for g in g_cands}
    for r in sorted(r_cands, key=lambda x: (len(repr(x)), abs(x - r_fit))):
        for g in sorted(g_cands, key=lambda x: (len(repr(x)), abs(x - cs[0]))):
            for rname, rf in ROUNDERS:
                # Brut d'abord : Luau calcule aussi en double, 25*1.4^2 = 48.999… -> floor = 48
                for fix in (lambda v: v, snap):
                    if all(rf(fix(g * r ** n)) == c for n, c in zip(ns, cs)):
                        return g, r, rname
    return None


def cmd_curve(args):
    if args.values:
        cs = [num(v) for v in args.values.split(";" if ";" in args.values else ",")]
        ns = list(range(args.start, args.start + len(cs)))
    else:
        rows = read_pairs(args.file)
        ns = [float(r[0]) for r in rows]
        cs = [num(r[1]) for r in rows]
    print(f"{len(cs)} points, niveaux {ns[0]:g}..{ns[-1]:g}")
    ratios = [cs[i + 1] / cs[i] for i in range(len(cs) - 1) if cs[i]]
    diffs = [cs[i + 1] - cs[i] for i in range(len(cs) - 1)]
    if ratios:
        rs = sorted(ratios)
        print(f"Ratios successifs  : min {rs[0]:.4f}  médiane {rs[len(rs)//2]:.4f}  max {rs[-1]:.4f}")
    if diffs:
        ds = sorted(diffs)
        print(f"Différences        : min {ds[0]:.4g}  médiane {ds[len(ds)//2]:.4g}  max {ds[-1]:.4g}")
    print()
    results = []
    for name, f, formula in fit_models(ns, cs):
        errs = [abs(f(n) - c) / abs(c) for n, c in zip(ns, cs) if c]
        mx = max(errs) if errs else 0
        rounding = {}
        for rname, rf in (("floor", math.floor), ("round", lambda x: math.floor(x + 0.5)), ("ceil", math.ceil)):
            rounding[rname] = sum(1 for n, c in zip(ns, cs) if rf(f(n)) == c)
        best_r = max(rounding, key=rounding.get)
        results.append((mx, name, formula, best_r, rounding[best_r], f))
    results.sort(key=lambda r: r[0])
    print(f"{'modèle':<13}{'erreur max %':>13}  formule")
    for mx, name, formula, br, hits, _ in results:
        print(f"{name:<13}{100*mx:>13.3f}  {formula}   [{br} exact sur {hits}/{len(cs)}]")
    mx, name, formula, br, hits, f = results[0]
    print(f"\nMeilleur : {name} ({formula}), erreur max {100*mx:.3f} %")
    nice = nice_geometric(ns, cs, ratios) if all(c > 0 for c in cs) else None
    if nice:
        g0, r, rname = nice
        print(f"=> Géométrique exact, paramètres ronds : base = {g0:g}, croissance = {r:g}, arrondi {rname} "
              f"-> Luau : {lua_round(rname, f'{g0:g} * {r:g} ^ level')}  (confiance A)")
        f = lambda n, g0=g0, r=r: g0 * r ** n
    elif hits == len(cs):
        print(f"=> {name} : arrondi {br} reproduit TOUS les points -> {lua_round(br, '<formule>')}  (confiance A)")
    elif mx < 0.01:
        print("Erreur < 1 % mais arrondi non exact : vérifier la lecture des valeurs ou un arrondi d'affichage (K/M).")
    else:
        print("Aucun modèle simple sous 1 % : courbe par paliers ou table explicite -> utiliser curve = \"table\".")
    if args.predict:
        print("\nPrévisions :")
        for n in range(int(ns[-1]) + 1, int(ns[-1]) + 1 + args.predict):
            print(f"  niveau {n}: {f(n):.6g}")


# ---------------------------------------------------------------- mult
def cmd_mult(args):
    b0, a, b, ab = args.base, args.a, args.b, args.ab
    add = b0 * (1 + (a / b0 - 1) + (b / b0 - 1))
    mul = b0 * (a / b0) * (b / b0)
    print(f"Prévu si additif       : {add:.6g}  (écart {100*(ab-add)/ab:+.2f} %)")
    print(f"Prévu si multiplicatif : {mul:.6g}  (écart {100*(ab-mul)/ab:+.2f} %)")
    best = "additif" if abs(ab - add) < abs(ab - mul) else "multiplicatif"
    print(f"=> Cumul {best} (vérifier avec un 3e bonus si l'écart entre les deux hypothèses est < 3 %)")


# ---------------------------------------------------------------- milestones
def cmd_milestones(args):
    rows = read_pairs(args.file)
    print(f"{'jalon':<28}{'original':>10}{'clone':>10}{'écart %':>10}  verdict (±{args.tol:g} %)")
    for r in rows:
        o, c = secs(r[1]), secs(r[2])
        d = 100 * (c - o) / o if o else 0
        print(f"{r[0]:<28}{o:>10.0f}{c:>10.0f}{d:>+10.1f}  {'OK' if abs(d) <= args.tol else 'À CORRIGER'}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("rate"); p.add_argument("file"); p.add_argument("--resolution")
    p = sub.add_parser("curve"); p.add_argument("file", nargs="?"); p.add_argument("--values")
    p.add_argument("--start", type=int, default=0); p.add_argument("--predict", type=int, default=0)
    p = sub.add_parser("mult")
    for k in ("base", "a", "b", "ab"):
        p.add_argument(f"--{k}", type=float, required=True)
    p = sub.add_parser("milestones"); p.add_argument("file"); p.add_argument("--tol", type=float, default=10)
    args = ap.parse_args()
    if args.cmd == "curve" and not (args.file or args.values):
        sys.exit("curve : fichier CSV ou --values requis")
    {"rate": cmd_rate, "curve": cmd_curve, "mult": cmd_mult, "milestones": cmd_milestones}[args.cmd](args)


if __name__ == "__main__":
    main()
