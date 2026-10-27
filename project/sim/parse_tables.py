#!/usr/bin/env python3
"""Parse the DES permutation/S-box tables out of the Wikipedia
'DES supplementary material' page (dessupp.html) and emit des_tables.py.

Validation: the generated tables are used by des_ref.py and the whole
implementation is cross-checked against pycryptodome (and openssl) vectors.
"""
import re, json

html = open("dessupp.html", encoding="utf-8").read()

# Walk in order, tracking nearest preceding heading text
tokens = re.findall(r"<h[23].*?</h[23]>|<table[^>]*class=\"[^\"]*wikitable[^\"]*\".*?</table>", html, re.S)

def heading_of(tok):
    t = re.sub(r"<[^>]+>", "", tok)
    return re.sub(r"\s+", " ", t).strip()

def table_nums(tok):
    rows = re.findall(r"<tr.*?</tr>", tok, re.S)
    out = []
    for r in rows:
        cells = re.findall(r"<t[dh][^>]*>(.*?)</t[dh]>", r, re.S)
        vals = []
        ok = True
        for c in cells:
            c = re.sub(r"<[^>]+>", "", c)
            c = c.replace("&#160;", " ").replace("&nbsp;", " ").strip()
            if c == "":
                continue
            if re.fullmatch(r"-?\d+", c):
                vals.append(int(c))
            else:
                ok = False
                break
        if ok and vals:
            out.append(vals)
    return out

tables = {}
cur = "?"
for tok in tokens:
    if tok.startswith("<h"):
        cur = heading_of(tok)
    else:
        tables.setdefault(cur, []).append(table_nums(tok))

for k, v in tables.items():
    print(k, "->", [ (len(t), max((len(r) for r in t), default=0)) for t in v ])
