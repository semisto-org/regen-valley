#!/usr/bin/env python3
"""Taux de drop : estimation, intervalles de Wilson, test du khi2 contre les taux affichés,
taille d'échantillon à prévoir, borne pour un résultat jamais obtenu.

Exemples :
  python3 drops.py --counts "r1=412,r2=71,r3=15,r4=2"
  python3 drops.py --counts "r1=412,r2=71,r3=15,r4=2" --expected "r1=80,r2=15,r3=4,r4=1"
  python3 drops.py --csv tirages.csv [--column resultat] [--expected ...]
  python3 drops.py --plan 0.05 --margin 0.01      # essais nécessaires pour p≈5 % à ±1 pt
  python3 drops.py --zero 300                     # jamais obtenu en 300 essais -> borne sup.

--expected accepte des pourcentages ou des poids (normalisés automatiquement).
Pur Python 3, aucune dépendance.
"""
import argparse
import csv
import math
import sys
from collections import OrderedDict


def parse_pairs(text):
    out = OrderedDict()
    for part in text.split(","):
        part = part.strip()
        if not part:
            continue
        if "=" not in part:
            sys.exit(f"Format attendu nom=valeur, reçu : {part!r}")
        k, v = part.split("=", 1)
        out[k.strip()] = float(v.strip().replace("%", ""))
    return out


def wilson(k, n, z=1.96):
    if n == 0:
        return 0.0, 1.0
    p = k / n
    den = 1 + z * z / n
    centre = (p + z * z / (2 * n)) / den
    half = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / den
    return max(0.0, centre - half), min(1.0, centre + half)


def gammaincc(a, x):
    """Gamma incomplète supérieure régularisée Q(a, x)."""
    if x <= 0:
        return 1.0
    lg = -x + a * math.log(x) - math.lgamma(a)
    if x < a + 1:  # série pour P, puis 1 - P
        ap, s, d = a, 1.0 / a, 1.0 / a
        for _ in range(10000):
            ap += 1
            d *= x / ap
            s += d
            if abs(d) < abs(s) * 1e-15:
                break
        return max(0.0, 1.0 - s * math.exp(lg))
    tiny = 1e-300  # fraction continue (Lentz) pour Q
    b = x + 1 - a
    c = 1 / tiny
    d = 1 / b
    h = d
    for i in range(1, 10000):
        an = -i * (i - a)
        b += 2
        d = an * d + b
        d = tiny if abs(d) < tiny else d
        c = b + an / c
        c = tiny if abs(c) < tiny else c
        d = 1 / d
        delta = d * c
        h *= delta
        if abs(delta - 1) < 1e-15:
            break
    return math.exp(lg) * h


def chi2_pvalue(stat, df):
    return gammaincc(df / 2.0, stat / 2.0)


def report(counts, expected=None, z=1.96):
    n = sum(counts.values())
    if n == 0:
        sys.exit("Aucun tirage.")
    print(f"Tirages : n = {int(n)}   (IC à {'95' if abs(z-1.96)<1e-9 else z} %)")
    exp_p = None
    if expected:
        missing = [k for k in expected if k not in counts]
        for k in missing:
            counts[k] = 0
        extra = [k for k in counts if k not in expected]
        if extra:
            sys.exit(f"Résultats sans taux attendu : {extra}")
        tot = sum(expected.values())
        exp_p = {k: v / tot for k, v in expected.items()}
    head = f"{'résultat':<14}{'obs':>7}{'p̂ %':>9}{'IC bas %':>10}{'IC haut %':>11}"
    if exp_p:
        head += f"{'attendu %':>11}{'dans IC':>9}"
    print(head)
    for k, c in counts.items():
        lo, hi = wilson(c, n, z)
        line = f"{k:<14}{int(c):>7}{100*c/n:>9.2f}{100*lo:>10.2f}{100*hi:>11.2f}"
        if exp_p:
            e = exp_p[k]
            line += f"{100*e:>11.2f}{('oui' if lo <= e <= hi else 'NON'):>9}"
        print(line)
    if not exp_p:
        return
    # Regroupe les catégories à effectif attendu < 5 (condition de validité du khi2)
    groups, pool_o, pool_e = [], 0.0, 0.0
    for k in counts:
        e = n * exp_p[k]
        if e < 5:
            pool_o += counts[k]
            pool_e += e
        else:
            groups.append((counts[k], e))
    if pool_e > 0:
        groups.append((pool_o, pool_e))
    if len(groups) < 2:
        print("\nKhi2 impossible : trop peu de tirages pour les taux attendus. Augmenter n (voir --plan).")
        return
    stat = sum((o - e) ** 2 / e for o, e in groups)
    df = len(groups) - 1
    p = chi2_pvalue(stat, df)
    print(f"\nKhi2 = {stat:.3f}, ddl = {df}, p-value = {p:.4f}")
    if pool_e > 0:
        print("(catégories à effectif attendu < 5 regroupées)")
    if p < 0.05:
        print("=> Écart significatif : les taux affichés/supposés ne collent pas aux observations "
              "(bonus de chance actif ? pity ? taux affichés arrondis ?).")
    else:
        print("=> Compatible avec les taux attendus (confiance A si n ≥ 100 et taux affichés en jeu).")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--counts", help='ex. "r1=412,r2=71"')
    ap.add_argument("--csv", help="un tirage par ligne")
    ap.add_argument("--column", help="colonne du CSV (défaut : 1re)")
    ap.add_argument("--expected", help='taux attendus, ex. "r1=80,r2=15,r3=4,r4=1"')
    ap.add_argument("--plan", type=float, help="taux supposé p (0-1) pour calculer n")
    ap.add_argument("--margin", type=float, default=0.01, help="demi-largeur voulue de l'IC (0-1)")
    ap.add_argument("--zero", type=int, help="nb d'essais sans jamais obtenir le résultat")
    ap.add_argument("--z", type=float, default=1.96)
    a = ap.parse_args()

    if a.plan is not None:
        n = math.ceil(a.z ** 2 * a.plan * (1 - a.plan) / a.margin ** 2)
        print(f"p ≈ {100*a.plan:.2f} %, marge ±{100*a.margin:.2f} pt -> n ≈ {n} essais")
        if n > 500:
            print("Trop pour un jeu à rythme humain : s'appuyer sur les taux affichés / wiki "
                  "et vérifier seulement leur compatibilité avec un petit échantillon (confiance B/C).")
        return
    if a.zero is not None:
        ub = 1 - 0.05 ** (1 / a.zero)
        print(f"0 succès sur {a.zero} essais -> p < {100*ub:.3f} % à 95 % (règle de trois : {100*3/a.zero:.3f} %)")
        return

    counts = OrderedDict()
    if a.counts:
        counts = OrderedDict((k, int(v)) for k, v in parse_pairs(a.counts).items())
    elif a.csv:
        with open(a.csv, newline="", encoding="utf-8") as f:
            rows = list(csv.DictReader(l for l in f if l.strip() and not l.lstrip().startswith("#")))
        if not rows:
            sys.exit("CSV vide.")
        col = a.column or list(rows[0].keys())[0]
        for r in rows:
            v = (r.get(col) or "").strip()
            if v:
                counts[v] = counts.get(v, 0) + 1
    else:
        ap.print_help()
        return
    report(counts, parse_pairs(a.expected) if a.expected else None, a.z)


if __name__ == "__main__":
    main()
