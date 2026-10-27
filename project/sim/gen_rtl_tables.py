#!/usr/bin/env python3
"""Generate des_perm.vh - Verilog-2001 functions for every fixed DES
permutation and S-box, from the validated tables in des_tables.py.

Machine-generated: do not hand-edit. Bit numbering in the RTL: x[63] is the
leftmost / most significant bit, equal to DES bit 1 (FIPS 46-3 order).
"""
from des_tables import IP, FP, E, P, PC1, PC2, SHIFT, SBOX

L = []
def w(s=""):
    L.append(s)

w("// des_perm.vh -- MACHINE GENERATED from validated DES tables (see gen_rtl_tables.py).")
w("// Bit order: x[63] = leftmost bit = DES bit 1 (FIPS 46-3 numbering).")
w()

def perm_func(name, table, wout, win, indoc):
    w("function [%d:0] %s; // %s" % (wout - 1, name, indoc))
    w("  input [%d:0] x;" % (win - 1))
    w("  begin")
    for i, src in enumerate(table):
        w("    %s[%d] = x[%d];" % (name, wout - 1 - i, win - src))
    w("  end")
    w("endfunction")
    w()

perm_func("des_ip",   IP,  64, 64, "Initial permutation, 64->64")
perm_func("des_fp",   FP,  64, 64, "Final permutation (IP^-1)")
perm_func("des_e",    E,   48, 32, "Expansion E, 32->48")
perm_func("des_p",    P,   32, 32, "Permutation P")

def pc_func(name, table, wout, indoc):
    w("function [%d:0] %s; // %s" % (wout - 1, name, indoc))
    w("  input [55:0] cd;")
    w("  begin")
    for i, src in enumerate(table):
        w("    %s[%d] = cd[%d];" % (name, wout - 1 - i, 56 - src))
    w("  end")
    w("endfunction")
    w()

# PC-1 indexes 1..64 over the key (not 1..56), so emit a 64-bit-key form:
w("function [55:0] des_pc1; // PC-1: 64-bit key -> 56-bit C||D (parity dropped)")
w("  input [63:0] k;")
w("  begin")
for i, src in enumerate(PC1):
    w("    des_pc1[%d] = k[%d];" % (56 - 1 - i, 64 - src))
w("  end")
w("endfunction")
w()

pc_func("des_pc2", PC2, 48, "PC-2: 56-bit C||D -> 48-bit subkey")

# S-boxes: row = b1 b6, col = b2..b5
for i in range(8):
    w("function [3:0] des_s%d;" % (i + 1))
    w("  input [5:0] in;")
    w("  reg [3:0] r;   // row = {b1,b6}")
    w("  reg [3:0] c;   // col = b2..b5")
    w("  begin")
    w("    r = {in[5], in[0]};")
    w("    c = in[4:1];")
    w("    case ({r, c})")
    for row in range(4):
        b1, b6 = (row >> 1) & 1, row & 1
        for col in range(16):
            # SBOX[i] is indexed by the 6-bit chunk {b1, col=b2..b5, b6}
            v = SBOX[i][(b1 << 5) | (col << 1) | b6]
            w("      8'h%02X: des_s%d = 4'h%X;" % ((row << 4) | col, i + 1, v))
    w("      default: des_s%d = 4'h0;" % (i + 1))
    w("    endcase")
    w("  end")
    w("endfunction")
    w()

open("des_perm.vh", "w").write("\n".join(L) + "\n")
print("wrote des_perm.vh, %d lines" % len(L))
print("SHIFT =", SHIFT)
