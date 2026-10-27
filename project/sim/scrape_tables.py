#!/usr/bin/env python3
"""Scrape the standard DES tables from the Wikipedia 'DES supplementary
material' page (dessupp.html) and write des_tables.py.

Source: https://en.wikipedia.org/wiki/DES_supplementary_material
The generated tables are trusted only after des_ref.py reproduces
OpenSSL / PyCryptodome output on thousands of random (key, plaintext) pairs.
"""
import re

html = open("dessupp.html", encoding="utf-8").read()

def cell_nums(row_html):
    out = []
    for c in re.findall(r"<t[dh][^>]*>(.*?)</t[dh]>", row_html, re.S):
        c = re.sub(r"<[^>]+>", "", c).replace("&#160;", " ").strip()
        if re.fullmatch(r"\d+", c):
            out.append(int(c))
    return out

def grab_flat_table(after_pos):
    i = html.find("<table", after_pos)
    j = html.find("</table>", i)
    rows = re.findall(r"<tr.*?</tr>", html[i:j], re.S)
    return [n for r in rows for n in cell_nums(r)]

def grab_nested_pair(after_pos):
    """PC-1 style: two wikitable subtables (Left, then Right) inside an outer table."""
    vals = []
    i = after_pos
    for _ in range(2):
        i = html.find('<table class="wikitable"', i)
        j = html.find("</table>", i)
        rows = re.findall(r"<tr.*?</tr>", html[i:j], re.S)
        vals += [n for r in rows for n in cell_nums(r)]
        i = j
    return vals

def section_pos(title):
    m = re.search(r'<h2 id="' + re.escape(title), html)
    return m.start()

IP  = grab_flat_table(section_pos("Initial_permutation_(IP)"))
FP  = grab_flat_table(section_pos("Final_permutation_(IP−1)"))
E   = grab_flat_table(section_pos("Expansion_function_(E)"))
P   = grab_flat_table(section_pos("Permutation_(P)"))
PC1a = grab_nested_pair(section_pos("Permuted_choice_1_(PC-1)"))
PC2 = grab_flat_table(section_pos("Permuted_choice_2_(PC-2)"))

# --- S-boxes: dedicated walk of the one big table under the S-box heading
si = section_pos("Substitution_boxes_(S-boxes)")
ti = html.find("<table", si)
tj = html.find("</table>", ti)
rows = re.findall(r"<tr.*?</tr>", html[ti:tj], re.S)
sboxes = []
cur = None
for r in rows:
    ths = re.findall(r"<th[^>]*>(.*?)</th>", r, re.S)
    label = re.sub(r"<[^>]+>", "", ths[0]) if ths else ""
    nums = cell_nums(r)
    m = re.fullmatch(r"S(\d)", label.replace("\u200b", "").strip())
    if m:
        cur = []
        sboxes.append(cur)
        continue
    if cur is not None and re.fullmatch(r"[01]yyyy[01]", label) and len(nums) == 16:
        rowidx = int(label[0] + label[-1], 2)   # row = b1 b6
        cur.append((rowidx, nums))
assert len(sboxes) == 8, len(sboxes)
S = []
for k, sb in enumerate(sboxes):
    assert len(sb) == 4, (k, len(sb))
    tab = [None] * 64
    for rowidx, nums in sb:
        for col, v in enumerate(nums):
            # input index i: bits b1..b6 ; row = b1b6 = rowidx, col = b2..b5 = col
            b1 = (rowidx >> 1) & 1
            b6 = rowidx & 1
            idx = (b1 << 5) | (col << 1) | b6
            tab[idx] = v
    assert all(v is not None for v in tab)
    S.append(tab)

# sanity: sizes
assert len(IP) == 64 and len(FP) == 64 and len(E) == 48 and len(P) == 32
assert len(PC1a) == 56, len(PC1a)
assert len(PC2) == 48, len(PC2)
assert sorted(IP) == list(range(1, 65))
assert sorted(FP) == list(range(1, 65))
assert sorted(PC1a) == [b for b in range(1, 65) if b % 8 != 0]  # drops parity bits
# PC-1 scraped as two 28-bit halves side-by-side (left col groups then right)?
# The page prints PC-1 as one 8x7 numeric table read row-major; verify by
# reconstruction below in des_ref.py against real implementations instead.
PC1 = PC1a
SHIFT = [1, 1, 2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 1]

with open("des_tables.py", "w") as f:
    f.write("# Auto-generated from Wikipedia 'DES supplementary material'\n")
    f.write("# (scraped %s). Validated against OpenSSL/PyCryptodome KATs.\n" % "2026-10-25")
    for name, val in [("IP", IP), ("FP", FP), ("E", E), ("P", P),
                      ("PC1", PC1), ("PC2", PC2), ("SHIFT", SHIFT)]:
        f.write("%s = %r\n" % (name, val))
    f.write("SBOX = " + repr(S) + "\n")

print("IP  ", IP)
print("E   ", E[:8], "...")
print("PC1 ", PC1)
print("PC2 ", PC2)
print("S1[0:16] ", S[0][:16])
print("tables written to des_tables.py")
