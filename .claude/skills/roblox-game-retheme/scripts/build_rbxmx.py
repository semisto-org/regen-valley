#!/usr/bin/env python3
"""Convertit un dossier de code Luau (structure Rojo) en fichiers .rbxmx à insérer dans Roblox Studio,
ou en sourcemap pour luau-lsp, ou en liste « chemin Roblox -> type -> fichier » pour l'injection MCP.

Conventions (identiques à Rojo) :
  dossier            -> Folder
  Nom.server.luau    -> Script
  Nom.client.luau    -> LocalScript
  Nom.luau / .lua    -> ModuleScript
  init.luau dans un dossier -> le dossier devient ce script (ModuleScript / Script / LocalScript)

Usage :
  python3 build_rbxmx.py <projet>                    # lit default.project.json, écrit <projet>/build/*.rbxmx
  python3 build_rbxmx.py <projet> --list             # chemins Roblox + classes (ordre de création)
  python3 build_rbxmx.py <projet> --sourcemap out.json

Installation manuelle dans Studio : clic droit sur le service cible (ex. ReplicatedStorage)
-> « Insert from File… » -> choisir le .rbxmx correspondant.
"""
import argparse
import json
import os
import sys
from xml.sax.saxutils import escape

SCRIPT_SUFFIXES = [(".server.luau", "Script"), (".client.luau", "LocalScript"),
                   (".server.lua", "Script"), (".client.lua", "LocalScript"),
                   (".luau", "ModuleScript"), (".lua", "ModuleScript")]


def classify(filename):
    for suf, cls in SCRIPT_SUFFIXES:
        if filename.endswith(suf):
            return filename[: -len(suf)], cls
    return None, None


def build_node(path, name):
    """Retourne un nœud {name, className, source?, file?, children}."""
    if os.path.isdir(path):
        entries = sorted(os.listdir(path))
        init = next((e for e in entries if classify(e)[0] == "init"), None)
        if init:
            _, cls = classify(init)
            with open(os.path.join(path, init), encoding="utf-8") as f:
                node = {"name": name, "className": cls, "source": f.read(), "file": os.path.join(path, init), "children": []}
        else:
            node = {"name": name, "className": "Folder", "children": []}
        for e in entries:
            if e == init or e.startswith("."):
                continue
            full = os.path.join(path, e)
            if os.path.isdir(full):
                node["children"].append(build_node(full, e))
            else:
                base, cls = classify(e)
                if cls:
                    with open(full, encoding="utf-8") as f:
                        node["children"].append({"name": base, "className": cls, "source": f.read(),
                                                 "file": full, "children": []})
        return node
    base, cls = classify(os.path.basename(path))
    with open(path, encoding="utf-8") as f:
        return {"name": name or base, "className": cls, "source": f.read(), "file": path, "children": []}


def roots_from_project(project_dir):
    """[(chemin Roblox du parent, nœud)] à partir de default.project.json."""
    with open(os.path.join(project_dir, "default.project.json"), encoding="utf-8") as f:
        tree = json.load(f)["tree"]
    roots = []

    def walk(obj, robloxPath):
        for key, val in obj.items():
            if key.startswith("$") or not isinstance(val, dict):
                continue
            if "$path" in val:
                roots.append((".".join(robloxPath), build_node(os.path.join(project_dir, val["$path"]), key)))
            else:
                walk(val, robloxPath + [key])

    walk(tree, [])
    return roots


def cdata(text):
    return "<![CDATA[" + text.replace("]]>", "]]]]><![CDATA[>") + "]]>"


def to_xml(node, counter, indent=1):
    pad = "\t" * indent
    counter[0] += 1
    out = [f'{pad}<Item class="{node["className"]}" referent="RBX{counter[0]}">', f"{pad}\t<Properties>",
           f'{pad}\t\t<string name="Name">{escape(node["name"])}</string>']
    if "source" in node:
        out.append(f'{pad}\t\t<ProtectedString name="Source">{cdata(node["source"])}</ProtectedString>')
    out.append(f"{pad}\t</Properties>")
    for c in node["children"]:
        out.extend(to_xml(c, counter, indent + 1))
    out.append(f"{pad}</Item>")
    return out


def write_rbxmx(node, path):
    lines = ['<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" '
             'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
             'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">']
    lines += to_xml(node, [0])
    lines.append("</roblox>")
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")


def flatten(node, parent_path, out):
    path = f"{parent_path}.{node['name']}"
    out.append((path, node["className"], node.get("file", "")))
    for c in node["children"]:
        flatten(c, path, out)


def sourcemap(project_dir, roots):
    services = {}
    for parent, node in roots:
        parts = parent.split(".")
        cur = services.setdefault(parts[0], {"name": parts[0], "className": parts[0], "children": []})
        for p in parts[1:]:
            nxt = next((c for c in cur["children"] if c["name"] == p), None)
            if not nxt:
                nxt = {"name": p, "className": p, "children": []}
                cur["children"].append(nxt)
            cur = nxt
        cur["children"].append(sm_node(project_dir, node))
    return {"name": "Game", "className": "DataModel", "filePaths": ["default.project.json"],
            "children": list(services.values())}


def sm_node(project_dir, node):
    n = {"name": node["name"], "className": node["className"]}
    if node.get("file"):
        n["filePaths"] = [os.path.relpath(node["file"], project_dir)]
    if node["children"]:
        n["children"] = [sm_node(project_dir, c) for c in node["children"]]
    return n


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("project", help="dossier contenant default.project.json")
    ap.add_argument("--out", help="dossier de sortie des .rbxmx (défaut : <projet>/build)")
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--sourcemap")
    a = ap.parse_args()
    roots = roots_from_project(a.project)
    if not roots:
        sys.exit("Aucun $path dans default.project.json")
    if a.list:
        for parent, node in roots:
            rows = []
            flatten(node, "game." + parent, rows)
            for path, cls, f in rows:
                print(f"{path}\t{cls}\t{os.path.relpath(f, a.project) if f else ''}")
        return
    if a.sourcemap:
        with open(a.sourcemap, "w", encoding="utf-8") as f:
            json.dump(sourcemap(a.project, roots), f, indent=1)
        print(f"sourcemap -> {a.sourcemap}")
        return
    out = a.out or os.path.join(a.project, "build")
    os.makedirs(out, exist_ok=True)
    for parent, node in roots:
        dest = os.path.join(out, f"{node['name']}.rbxmx")
        write_rbxmx(node, dest)
        print(f"{dest}  ->  insérer dans {parent}")


if __name__ == "__main__":
    main()
