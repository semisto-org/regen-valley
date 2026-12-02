#!/usr/bin/env python3
"""Exécute le code SERVEUR du jeu (structure Rojo) hors de Studio, dans le runtime Luau, avec une
simulation de l'API Roblox (horloge virtuelle, remotes, DataStore en mémoire), puis lance des tests
génériques lus depuis Config.Mechanics : choix de départ, revenu, entrées malveillantes, limitation
de débit, coûts d'upgrades, gacha (vérifications, distribution, pity), zones, rebirth, ProcessReceipt,
sauvegarde (verrou de session, BindToClose), formatage des nombres.

À lancer après chaque modification de Mechanics ou des services, AVANT l'injection dans Studio :
ça attrape les erreurs de logique en quelques secondes. Ne remplace pas le playtest (UI, physique, client).

Usage :
  python3 selftest_kit.py <projet> [--luau /chemin/luau] [--keep bundle.luau]

Runtime Luau : binaire `luau` (https://github.com/luau-lang/luau/releases, archive luau-<os>.zip).
"""
import argparse
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from build_rbxmx import roots_from_project, flatten  # noqa: E402

PARAMS = "script, game, workspace, task, os, Instance, warn, Color3, Enum, Font, ColorSequence, Vector3, CFrame, Random, require"


def build_bundle(project):
    with open(os.path.join(HERE, "selftest", "prelude.luau"), encoding="utf-8") as f:
        prelude = f.read()
    with open(os.path.join(HERE, "selftest", "tests.luau"), encoding="utf-8") as f:
        tests = f.read()
    rows = []
    for parent, node in roots_from_project(project):
        if parent.startswith("StarterPlayer") or parent.startswith("StarterGui"):
            continue  # code client : non exécuté ici
        flatten(node, "game." + parent, rows)
    parts = [prelude, "\n-- ================= modules du projet\n"]
    for path, cls, file in rows:
        parts.append(f'mkpath("{path}", "{cls}")\n')
    for path, cls, file in rows:
        if not file:
            continue
        with open(file, encoding="utf-8") as f:
            src = f.read()
        if src.startswith("--!"):
            src = src.split("\n", 1)[1] if "\n" in src else ""
        parts.append(f'-- {os.path.relpath(file, project)}\nSRC["{path}"] = function({PARAMS})\n{src}\nend\n')
    parts.append("\n-- ================= tests\n")
    parts.append(tests.replace("--!nocheck\n", "", 1))
    return "".join(parts)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("project")
    ap.add_argument("--luau", default=shutil.which("luau") or "luau")
    ap.add_argument("--keep", help="écrire le bundle généré à ce chemin")
    a = ap.parse_args()
    bundle = build_bundle(a.project)
    path = a.keep or os.path.join(a.project, ".selftest_bundle.luau")
    with open(path, "w", encoding="utf-8") as f:
        f.write(bundle)
    try:
        proc = subprocess.run([a.luau, path], capture_output=True, text=True, timeout=300)
    except FileNotFoundError:
        sys.exit(f"Runtime Luau introuvable ({a.luau}). Télécharger luau-<os>.zip depuis "
                 "https://github.com/luau-lang/luau/releases et passer --luau <chemin>.")
    finally:
        if not a.keep and os.path.exists(path):
            os.remove(path)
    out = proc.stdout + proc.stderr
    print(out)
    ok = proc.returncode == 0 and "RESULT pass=" in out and " fail=0" in out
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
