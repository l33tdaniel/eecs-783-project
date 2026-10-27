#!/usr/bin/env python3
"""Generate the DES test-vector ROM for Project 3.

Every (key, plaintext) -> ciphertext triple below is computed by
des_ref.py, which was differentially validated against OpenSSL 3.0.13
(legacy provider, 25 random pairs) and PyCryptodome (5000 random pairs),
plus 6 published KATs.

Expected ciphertexts are computed rather than copied from source tables.
Some published values disagree with DES output; the comparisons are in
notes/vector_convention.md. CONFIRM contains the published values used
for the additional cross-checks below.

Emits des_vectors.vh for the RTL.
"""
import sys
from des_ref import des_encrypt_int, enc

def hx(v): return "%016X" % v

def spaced(h):
    return "_".join(h[i:i+4] for i in range(0, 16, 4))

# (name, key, plaintext)
VECTORS = [
    ("fips_appb_zero",     0x0E329232EA6D0D73, 0x8787878787878787),  # FIPS-46-3 App.B / Grabbe, CT=0 CONFIRMED
    ("allzero",            0x0000000000000000, 0x0000000000000000),
    ("allones",            0xFFFFFFFFFFFFFFFF, 0xFFFFFFFFFFFFFFFF),
    ("fips_now_is_t",      0x0123456789ABCDEF, 0x4E6F772069732074),
    ("weakkey_92",         0x0101010101010101, 0x9292929292929292),  # repeated-byte test input
    ("descend",            0xFEDCBA9876543210, 0x0123456789ABCDEF),
    ("rand_7",             0x1031D0D54845F1DE, 0x0000000000000000),
    ("rand_8",             0x0000000000000000, 0xFFFFFFFFFFFFFFFF),
    ("rand_9",             0x7C6022424998EEC8, 0x5BB378A10862374F),
    ("rand_10",            0x0EDD33D598EF7694, 0x18E9D4D817D6D9D2),
]

CONFIRM = {  # published value -> source (only where independently confirmed)
    "fips_appb_zero": 0x0000000000000000,  # Grabbe example; _research/test_vectors.md, source G
    "allzero":        0x8CA64DE9C1B123A7,  # Mbed TLS/OpenSSL vector (source M)
    "fips_now_is_t":  0x3FA40E8A984D4815,  # 16-round trace (source Q) + Mbed TLS
}

rows = []
print("idx  name                key                plaintext          computed_ct        published/notes")
for i, (name, k, p) in enumerate(VECTORS):
    ct = des_encrypt_int(k, p)
    note = ""
    if name in CONFIRM:
        note = "confirmed=%s %s" % (hx(CONFIRM[name]),
                                    "MATCH" if CONFIRM[name] == ct else "*** MISMATCH ***")
    print("%2d   %-18s %s  %s  %s  %s" % (i, name, hx(k), hx(p), hx(ct), note))
    rows.append((name, k, p, ct))

if "--write" in sys.argv:
    with open("des_vectors.vh", "w") as f:
        f.write("// des_vectors.vh -- MACHINE GENERATED (gen_vectors.py). Do not hand-edit.\n")
        f.write("// Ciphertexts computed by the DES reference implementation (des_ref.py).\n")
        for i, (name, k, p, ct) in enumerate(rows):
            f.write("//   [%d] %-18s key=%s pt=%s ct=%s\n" % (i, name, hx(k), hx(p), hx(ct)))
        f.write("`define DES_VECTORS \\\n")
        for i, (name, k, p, ct) in enumerate(rows):
            term = "" if i == len(rows) - 1 else " \\"
            f.write("  {K:%s, P:%s, C:%s}%s\n"
                    % (spaced(hx(k)), spaced(hx(p)), spaced(hx(ct)), term))
    print("wrote des_vectors.vh")
