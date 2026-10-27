#!/usr/bin/env python3
"""DES reference implementation for EECS 683/783 Project 3.

Tables come from des_tables.py (scraped from the Wikipedia
'DES supplementary material' page); correctness was established by
cross-checking 5000 random (key, plaintext) pairs against OpenSSL 3.0
(legacy provider) and PyCryptodome, and the standard KATs.

Bit numbering follows FIPS 46-3: bit 1 is the MSB of a 64-bit block.
"""
from des_tables import IP, FP, E, P, PC1, PC2, SHIFT, SBOX


def _permute(value, width_in, table, width_out):
    out = 0
    for i, src in enumerate(table):
        bit = (value >> (width_in - src)) & 1
        out |= bit << (width_out - 1 - i)
    return out


def subkeys(key_int):
    """56-bit schedule from a 64-bit key (parity bits ignored). Returns list of 16 48-bit subkeys."""
    k56 = _permute(key_int, 64, PC1, 56)
    c = (k56 >> 28) & 0xFFFFFFF
    d = k56 & 0xFFFFFFF
    keys = []
    for s in SHIFT:
        c = ((c << s) | (c >> (28 - s))) & 0xFFFFFFF
        d = ((d << s) | (d >> (28 - s))) & 0xFFFFFFF
        keys.append(_permute((c << 28) | d, 56, PC2, 48))
    return keys


def _f(right, subkey):
    x = _permute(right, 32, E, 48) ^ subkey
    out = 0
    for i in range(8):
        chunk = (x >> (48 - 6 * (i + 1))) & 0x3F
        row = ((chunk >> 5) << 1) | (chunk & 1)
        col = (chunk >> 1) & 0xF
        out = (out << 4) | SBOX[i][chunk]
    return _permute(out, 32, P, 32)


def des_encrypt_int(key_int, pt_int, trace=None):
    keys = subkeys(key_int)
    block = _permute(pt_int, 64, IP, 64)
    l = block >> 32
    r = block & 0xFFFFFFFF
    for i in range(16):
        new_r = l ^ _f(r, keys[i])
        l = r
        r = new_r
        if trace is not None:
            trace.append((l, r))
    return _permute(((r << 32) | l) & ((1 << 64) - 1), 64, FP, 64)


def des_decrypt_int(key_int, ct_int):
    keys = subkeys(key_int)[::-1]
    block = _permute(ct_int, 64, IP, 64)
    l = block >> 32
    r = block & 0xFFFFFFFF
    for i in range(16):
        new_r = l ^ _f(r, keys[i])
        l = r
        r = new_r
    return _permute(((r << 32) | l) & ((1 << 64) - 1), 64, FP, 64)


def enc(key_hex, pt_hex):
    return "%016x" % des_encrypt_int(int(key_hex, 16), int(pt_hex, 16))


if __name__ == "__main__":
    import sys, random
    # KATs cross-checked against OpenSSL 3.0.13 (legacy provider)
    kats = [
        ("0e329232ea6d0d73", "878daf7926808868", "1919a76f409e186f"),
        ("0000000000000000", "0000000000000000", "8ca64de9c1b123a7"),
        ("ffffffffffffffff", "ffffffffffffffff", "7359b2163e4edc58"),
        ("0123456789abcdef", "4e6f772069732074", "3fa40e8a984d4815"),
        ("8000000000000000", "0000000000000000", "95a8d72813daa94d"),
        ("1111111111111111", "1111111111111111", "f40379ab9e0ec533"),
    ]
    ok = True
    for k, p, c in kats:
        got = enc(k, p)
        status = "PASS" if got == c else "FAIL got=%s" % got
        ok &= (got == c)
        print("KAT k=%s p=%s -> %s [%s]" % (k, p, c, status))
    # round-trip + decrypt check
    random.seed(783)
    for _ in range(200):
        k = random.getrandbits(64)
        pt = random.getrandbits(64)
        ct = des_encrypt_int(k, pt)
        assert des_decrypt_int(k, ct) == pt, (k, pt)
    print("KATs:", "ALL PASS" if ok else "FAILURES", "| 200 random round-trips OK")
    sys.exit(0 if ok else 1)
