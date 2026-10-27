// des_perm.vh -- MACHINE GENERATED from validated DES tables (see gen_rtl_tables.py).
// Bit order: x[63] = leftmost bit = DES bit 1 (FIPS 46-3 numbering).

function [63:0] des_ip; // Initial permutation, 64->64
  input [63:0] x;
  begin
    des_ip[63] = x[6];
    des_ip[62] = x[14];
    des_ip[61] = x[22];
    des_ip[60] = x[30];
    des_ip[59] = x[38];
    des_ip[58] = x[46];
    des_ip[57] = x[54];
    des_ip[56] = x[62];
    des_ip[55] = x[4];
    des_ip[54] = x[12];
    des_ip[53] = x[20];
    des_ip[52] = x[28];
    des_ip[51] = x[36];
    des_ip[50] = x[44];
    des_ip[49] = x[52];
    des_ip[48] = x[60];
    des_ip[47] = x[2];
    des_ip[46] = x[10];
    des_ip[45] = x[18];
    des_ip[44] = x[26];
    des_ip[43] = x[34];
    des_ip[42] = x[42];
    des_ip[41] = x[50];
    des_ip[40] = x[58];
    des_ip[39] = x[0];
    des_ip[38] = x[8];
    des_ip[37] = x[16];
    des_ip[36] = x[24];
    des_ip[35] = x[32];
    des_ip[34] = x[40];
    des_ip[33] = x[48];
    des_ip[32] = x[56];
    des_ip[31] = x[7];
    des_ip[30] = x[15];
    des_ip[29] = x[23];
    des_ip[28] = x[31];
    des_ip[27] = x[39];
    des_ip[26] = x[47];
    des_ip[25] = x[55];
    des_ip[24] = x[63];
    des_ip[23] = x[5];
    des_ip[22] = x[13];
    des_ip[21] = x[21];
    des_ip[20] = x[29];
    des_ip[19] = x[37];
    des_ip[18] = x[45];
    des_ip[17] = x[53];
    des_ip[16] = x[61];
    des_ip[15] = x[3];
    des_ip[14] = x[11];
    des_ip[13] = x[19];
    des_ip[12] = x[27];
    des_ip[11] = x[35];
    des_ip[10] = x[43];
    des_ip[9] = x[51];
    des_ip[8] = x[59];
    des_ip[7] = x[1];
    des_ip[6] = x[9];
    des_ip[5] = x[17];
    des_ip[4] = x[25];
    des_ip[3] = x[33];
    des_ip[2] = x[41];
    des_ip[1] = x[49];
    des_ip[0] = x[57];
  end
endfunction

function [63:0] des_fp; // Final permutation (IP^-1)
  input [63:0] x;
  begin
    des_fp[63] = x[24];
    des_fp[62] = x[56];
    des_fp[61] = x[16];
    des_fp[60] = x[48];
    des_fp[59] = x[8];
    des_fp[58] = x[40];
    des_fp[57] = x[0];
    des_fp[56] = x[32];
    des_fp[55] = x[25];
    des_fp[54] = x[57];
    des_fp[53] = x[17];
    des_fp[52] = x[49];
    des_fp[51] = x[9];
    des_fp[50] = x[41];
    des_fp[49] = x[1];
    des_fp[48] = x[33];
    des_fp[47] = x[26];
    des_fp[46] = x[58];
    des_fp[45] = x[18];
    des_fp[44] = x[50];
    des_fp[43] = x[10];
    des_fp[42] = x[42];
    des_fp[41] = x[2];
    des_fp[40] = x[34];
    des_fp[39] = x[27];
    des_fp[38] = x[59];
    des_fp[37] = x[19];
    des_fp[36] = x[51];
    des_fp[35] = x[11];
    des_fp[34] = x[43];
    des_fp[33] = x[3];
    des_fp[32] = x[35];
    des_fp[31] = x[28];
    des_fp[30] = x[60];
    des_fp[29] = x[20];
    des_fp[28] = x[52];
    des_fp[27] = x[12];
    des_fp[26] = x[44];
    des_fp[25] = x[4];
    des_fp[24] = x[36];
    des_fp[23] = x[29];
    des_fp[22] = x[61];
    des_fp[21] = x[21];
    des_fp[20] = x[53];
    des_fp[19] = x[13];
    des_fp[18] = x[45];
    des_fp[17] = x[5];
    des_fp[16] = x[37];
    des_fp[15] = x[30];
    des_fp[14] = x[62];
    des_fp[13] = x[22];
    des_fp[12] = x[54];
    des_fp[11] = x[14];
    des_fp[10] = x[46];
    des_fp[9] = x[6];
    des_fp[8] = x[38];
    des_fp[7] = x[31];
    des_fp[6] = x[63];
    des_fp[5] = x[23];
    des_fp[4] = x[55];
    des_fp[3] = x[15];
    des_fp[2] = x[47];
    des_fp[1] = x[7];
    des_fp[0] = x[39];
  end
endfunction

function [47:0] des_e; // Expansion E, 32->48
  input [31:0] x;
  begin
    des_e[47] = x[0];
    des_e[46] = x[31];
    des_e[45] = x[30];
    des_e[44] = x[29];
    des_e[43] = x[28];
    des_e[42] = x[27];
    des_e[41] = x[28];
    des_e[40] = x[27];
    des_e[39] = x[26];
    des_e[38] = x[25];
    des_e[37] = x[24];
    des_e[36] = x[23];
    des_e[35] = x[24];
    des_e[34] = x[23];
    des_e[33] = x[22];
    des_e[32] = x[21];
    des_e[31] = x[20];
    des_e[30] = x[19];
    des_e[29] = x[20];
    des_e[28] = x[19];
    des_e[27] = x[18];
    des_e[26] = x[17];
    des_e[25] = x[16];
    des_e[24] = x[15];
    des_e[23] = x[16];
    des_e[22] = x[15];
    des_e[21] = x[14];
    des_e[20] = x[13];
    des_e[19] = x[12];
    des_e[18] = x[11];
    des_e[17] = x[12];
    des_e[16] = x[11];
    des_e[15] = x[10];
    des_e[14] = x[9];
    des_e[13] = x[8];
    des_e[12] = x[7];
    des_e[11] = x[8];
    des_e[10] = x[7];
    des_e[9] = x[6];
    des_e[8] = x[5];
    des_e[7] = x[4];
    des_e[6] = x[3];
    des_e[5] = x[4];
    des_e[4] = x[3];
    des_e[3] = x[2];
    des_e[2] = x[1];
    des_e[1] = x[0];
    des_e[0] = x[31];
  end
endfunction

function [31:0] des_p; // Permutation P
  input [31:0] x;
  begin
    des_p[31] = x[16];
    des_p[30] = x[25];
    des_p[29] = x[12];
    des_p[28] = x[11];
    des_p[27] = x[3];
    des_p[26] = x[20];
    des_p[25] = x[4];
    des_p[24] = x[15];
    des_p[23] = x[31];
    des_p[22] = x[17];
    des_p[21] = x[9];
    des_p[20] = x[6];
    des_p[19] = x[27];
    des_p[18] = x[14];
    des_p[17] = x[1];
    des_p[16] = x[22];
    des_p[15] = x[30];
    des_p[14] = x[24];
    des_p[13] = x[8];
    des_p[12] = x[18];
    des_p[11] = x[0];
    des_p[10] = x[5];
    des_p[9] = x[29];
    des_p[8] = x[23];
    des_p[7] = x[13];
    des_p[6] = x[19];
    des_p[5] = x[2];
    des_p[4] = x[26];
    des_p[3] = x[10];
    des_p[2] = x[21];
    des_p[1] = x[28];
    des_p[0] = x[7];
  end
endfunction

function [55:0] des_pc1; // PC-1: 64-bit key -> 56-bit C||D (parity dropped)
  input [63:0] k;
  begin
    des_pc1[55] = k[7];
    des_pc1[54] = k[15];
    des_pc1[53] = k[23];
    des_pc1[52] = k[31];
    des_pc1[51] = k[39];
    des_pc1[50] = k[47];
    des_pc1[49] = k[55];
    des_pc1[48] = k[63];
    des_pc1[47] = k[6];
    des_pc1[46] = k[14];
    des_pc1[45] = k[22];
    des_pc1[44] = k[30];
    des_pc1[43] = k[38];
    des_pc1[42] = k[46];
    des_pc1[41] = k[54];
    des_pc1[40] = k[62];
    des_pc1[39] = k[5];
    des_pc1[38] = k[13];
    des_pc1[37] = k[21];
    des_pc1[36] = k[29];
    des_pc1[35] = k[37];
    des_pc1[34] = k[45];
    des_pc1[33] = k[53];
    des_pc1[32] = k[61];
    des_pc1[31] = k[4];
    des_pc1[30] = k[12];
    des_pc1[29] = k[20];
    des_pc1[28] = k[28];
    des_pc1[27] = k[1];
    des_pc1[26] = k[9];
    des_pc1[25] = k[17];
    des_pc1[24] = k[25];
    des_pc1[23] = k[33];
    des_pc1[22] = k[41];
    des_pc1[21] = k[49];
    des_pc1[20] = k[57];
    des_pc1[19] = k[2];
    des_pc1[18] = k[10];
    des_pc1[17] = k[18];
    des_pc1[16] = k[26];
    des_pc1[15] = k[34];
    des_pc1[14] = k[42];
    des_pc1[13] = k[50];
    des_pc1[12] = k[58];
    des_pc1[11] = k[3];
    des_pc1[10] = k[11];
    des_pc1[9] = k[19];
    des_pc1[8] = k[27];
    des_pc1[7] = k[35];
    des_pc1[6] = k[43];
    des_pc1[5] = k[51];
    des_pc1[4] = k[59];
    des_pc1[3] = k[36];
    des_pc1[2] = k[44];
    des_pc1[1] = k[52];
    des_pc1[0] = k[60];
  end
endfunction

function [47:0] des_pc2; // PC-2: 56-bit C||D -> 48-bit subkey
  input [55:0] cd;
  begin
    des_pc2[47] = cd[42];
    des_pc2[46] = cd[39];
    des_pc2[45] = cd[45];
    des_pc2[44] = cd[32];
    des_pc2[43] = cd[55];
    des_pc2[42] = cd[51];
    des_pc2[41] = cd[53];
    des_pc2[40] = cd[28];
    des_pc2[39] = cd[41];
    des_pc2[38] = cd[50];
    des_pc2[37] = cd[35];
    des_pc2[36] = cd[46];
    des_pc2[35] = cd[33];
    des_pc2[34] = cd[37];
    des_pc2[33] = cd[44];
    des_pc2[32] = cd[52];
    des_pc2[31] = cd[30];
    des_pc2[30] = cd[48];
    des_pc2[29] = cd[40];
    des_pc2[28] = cd[49];
    des_pc2[27] = cd[29];
    des_pc2[26] = cd[36];
    des_pc2[25] = cd[43];
    des_pc2[24] = cd[54];
    des_pc2[23] = cd[15];
    des_pc2[22] = cd[4];
    des_pc2[21] = cd[25];
    des_pc2[20] = cd[19];
    des_pc2[19] = cd[9];
    des_pc2[18] = cd[1];
    des_pc2[17] = cd[26];
    des_pc2[16] = cd[16];
    des_pc2[15] = cd[5];
    des_pc2[14] = cd[11];
    des_pc2[13] = cd[23];
    des_pc2[12] = cd[8];
    des_pc2[11] = cd[12];
    des_pc2[10] = cd[7];
    des_pc2[9] = cd[17];
    des_pc2[8] = cd[0];
    des_pc2[7] = cd[22];
    des_pc2[6] = cd[3];
    des_pc2[5] = cd[10];
    des_pc2[4] = cd[14];
    des_pc2[3] = cd[6];
    des_pc2[2] = cd[20];
    des_pc2[1] = cd[27];
    des_pc2[0] = cd[24];
  end
endfunction

function [3:0] des_s1;
  input [5:0] in;
  reg [3:0] r;   // row = {b1,b6}
  reg [3:0] c;   // col = b2..b5
  begin
    r = {in[5], in[0]};
    c = in[4:1];
    case ({r, c})
      8'h00: des_s1 = 4'hE;
      8'h01: des_s1 = 4'h4;
      8'h02: des_s1 = 4'hD;
      8'h03: des_s1 = 4'h1;
      8'h04: des_s1 = 4'h2;
      8'h05: des_s1 = 4'hF;
      8'h06: des_s1 = 4'hB;
      8'h07: des_s1 = 4'h8;
      8'h08: des_s1 = 4'h3;
      8'h09: des_s1 = 4'hA;
      8'h0A: des_s1 = 4'h6;
      8'h0B: des_s1 = 4'hC;
      8'h0C: des_s1 = 4'h5;
      8'h0D: des_s1 = 4'h9;
      8'h0E: des_s1 = 4'h0;
      8'h0F: des_s1 = 4'h7;
      8'h10: des_s1 = 4'h0;
      8'h11: des_s1 = 4'hF;
      8'h12: des_s1 = 4'h7;
      8'h13: des_s1 = 4'h4;
      8'h14: des_s1 = 4'hE;
      8'h15: des_s1 = 4'h2;
      8'h16: des_s1 = 4'hD;
      8'h17: des_s1 = 4'h1;
      8'h18: des_s1 = 4'hA;
      8'h19: des_s1 = 4'h6;
      8'h1A: des_s1 = 4'hC;
      8'h1B: des_s1 = 4'hB;
      8'h1C: des_s1 = 4'h9;
      8'h1D: des_s1 = 4'h5;
      8'h1E: des_s1 = 4'h3;
      8'h1F: des_s1 = 4'h8;
      8'h20: des_s1 = 4'h4;
      8'h21: des_s1 = 4'h1;
      8'h22: des_s1 = 4'hE;
      8'h23: des_s1 = 4'h8;
      8'h24: des_s1 = 4'hD;
      8'h25: des_s1 = 4'h6;
      8'h26: des_s1 = 4'h2;
      8'h27: des_s1 = 4'hB;
      8'h28: des_s1 = 4'hF;
      8'h29: des_s1 = 4'hC;
      8'h2A: des_s1 = 4'h9;
      8'h2B: des_s1 = 4'h7;
      8'h2C: des_s1 = 4'h3;
      8'h2D: des_s1 = 4'hA;
      8'h2E: des_s1 = 4'h5;
      8'h2F: des_s1 = 4'h0;
      8'h30: des_s1 = 4'hF;
      8'h31: des_s1 = 4'hC;
      8'h32: des_s1 = 4'h8;
      8'h33: des_s1 = 4'h2;
      8'h34: des_s1 = 4'h4;
      8'h35: des_s1 = 4'h9;
      8'h36: des_s1 = 4'h1;
      8'h37: des_s1 = 4'h7;
      8'h38: des_s1 = 4'h5;
      8'h39: des_s1 = 4'hB;
      8'h3A: des_s1 = 4'h3;
      8'h3B: des_s1 = 4'hE;
      8'h3C: des_s1 = 4'hA;
      8'h3D: des_s1 = 4'h0;
      8'h3E: des_s1 = 4'h6;
      8'h3F: des_s1 = 4'hD;
      default: des_s1 = 4'h0;
    endcase
  end
endfunction

function [3:0] des_s2;
  input [5:0] in;
  reg [3:0] r;   // row = {b1,b6}
  reg [3:0] c;   // col = b2..b5
  begin
    r = {in[5], in[0]};
    c = in[4:1];
    case ({r, c})
      8'h00: des_s2 = 4'hF;
      8'h01: des_s2 = 4'h1;
      8'h02: des_s2 = 4'h8;
      8'h03: des_s2 = 4'hE;
      8'h04: des_s2 = 4'h6;
      8'h05: des_s2 = 4'hB;
      8'h06: des_s2 = 4'h3;
      8'h07: des_s2 = 4'h4;
      8'h08: des_s2 = 4'h9;
      8'h09: des_s2 = 4'h7;
      8'h0A: des_s2 = 4'h2;
      8'h0B: des_s2 = 4'hD;
      8'h0C: des_s2 = 4'hC;
      8'h0D: des_s2 = 4'h0;
      8'h0E: des_s2 = 4'h5;
      8'h0F: des_s2 = 4'hA;
      8'h10: des_s2 = 4'h3;
      8'h11: des_s2 = 4'hD;
      8'h12: des_s2 = 4'h4;
      8'h13: des_s2 = 4'h7;
      8'h14: des_s2 = 4'hF;
      8'h15: des_s2 = 4'h2;
      8'h16: des_s2 = 4'h8;
      8'h17: des_s2 = 4'hE;
      8'h18: des_s2 = 4'hC;
      8'h19: des_s2 = 4'h0;
      8'h1A: des_s2 = 4'h1;
      8'h1B: des_s2 = 4'hA;
      8'h1C: des_s2 = 4'h6;
      8'h1D: des_s2 = 4'h9;
      8'h1E: des_s2 = 4'hB;
      8'h1F: des_s2 = 4'h5;
      8'h20: des_s2 = 4'h0;
      8'h21: des_s2 = 4'hE;
      8'h22: des_s2 = 4'h7;
      8'h23: des_s2 = 4'hB;
      8'h24: des_s2 = 4'hA;
      8'h25: des_s2 = 4'h4;
      8'h26: des_s2 = 4'hD;
      8'h27: des_s2 = 4'h1;
      8'h28: des_s2 = 4'h5;
      8'h29: des_s2 = 4'h8;
      8'h2A: des_s2 = 4'hC;
      8'h2B: des_s2 = 4'h6;
      8'h2C: des_s2 = 4'h9;
      8'h2D: des_s2 = 4'h3;
      8'h2E: des_s2 = 4'h2;
      8'h2F: des_s2 = 4'hF;
      8'h30: des_s2 = 4'hD;
      8'h31: des_s2 = 4'h8;
      8'h32: des_s2 = 4'hA;
      8'h33: des_s2 = 4'h1;
      8'h34: des_s2 = 4'h3;
      8'h35: des_s2 = 4'hF;
      8'h36: des_s2 = 4'h4;
      8'h37: des_s2 = 4'h2;
      8'h38: des_s2 = 4'hB;
      8'h39: des_s2 = 4'h6;
      8'h3A: des_s2 = 4'h7;
      8'h3B: des_s2 = 4'hC;
      8'h3C: des_s2 = 4'h0;
      8'h3D: des_s2 = 4'h5;
      8'h3E: des_s2 = 4'hE;
      8'h3F: des_s2 = 4'h9;
      default: des_s2 = 4'h0;
    endcase
  end
endfunction

function [3:0] des_s3;
  input [5:0] in;
  reg [3:0] r;   // row = {b1,b6}
  reg [3:0] c;   // col = b2..b5
  begin
    r = {in[5], in[0]};
    c = in[4:1];
    case ({r, c})
      8'h00: des_s3 = 4'hA;
      8'h01: des_s3 = 4'h0;
      8'h02: des_s3 = 4'h9;
      8'h03: des_s3 = 4'hE;
      8'h04: des_s3 = 4'h6;
      8'h05: des_s3 = 4'h3;
      8'h06: des_s3 = 4'hF;
      8'h07: des_s3 = 4'h5;
      8'h08: des_s3 = 4'h1;
      8'h09: des_s3 = 4'hD;
      8'h0A: des_s3 = 4'hC;
      8'h0B: des_s3 = 4'h7;
      8'h0C: des_s3 = 4'hB;
      8'h0D: des_s3 = 4'h4;
      8'h0E: des_s3 = 4'h2;
      8'h0F: des_s3 = 4'h8;
      8'h10: des_s3 = 4'hD;
      8'h11: des_s3 = 4'h7;
      8'h12: des_s3 = 4'h0;
      8'h13: des_s3 = 4'h9;
      8'h14: des_s3 = 4'h3;
      8'h15: des_s3 = 4'h4;
      8'h16: des_s3 = 4'h6;
      8'h17: des_s3 = 4'hA;
      8'h18: des_s3 = 4'h2;
      8'h19: des_s3 = 4'h8;
      8'h1A: des_s3 = 4'h5;
      8'h1B: des_s3 = 4'hE;
      8'h1C: des_s3 = 4'hC;
      8'h1D: des_s3 = 4'hB;
      8'h1E: des_s3 = 4'hF;
      8'h1F: des_s3 = 4'h1;
      8'h20: des_s3 = 4'hD;
      8'h21: des_s3 = 4'h6;
      8'h22: des_s3 = 4'h4;
      8'h23: des_s3 = 4'h9;
      8'h24: des_s3 = 4'h8;
      8'h25: des_s3 = 4'hF;
      8'h26: des_s3 = 4'h3;
      8'h27: des_s3 = 4'h0;
      8'h28: des_s3 = 4'hB;
      8'h29: des_s3 = 4'h1;
      8'h2A: des_s3 = 4'h2;
      8'h2B: des_s3 = 4'hC;
      8'h2C: des_s3 = 4'h5;
      8'h2D: des_s3 = 4'hA;
      8'h2E: des_s3 = 4'hE;
      8'h2F: des_s3 = 4'h7;
      8'h30: des_s3 = 4'h1;
      8'h31: des_s3 = 4'hA;
      8'h32: des_s3 = 4'hD;
      8'h33: des_s3 = 4'h0;
      8'h34: des_s3 = 4'h6;
      8'h35: des_s3 = 4'h9;
      8'h36: des_s3 = 4'h8;
      8'h37: des_s3 = 4'h7;
      8'h38: des_s3 = 4'h4;
      8'h39: des_s3 = 4'hF;
      8'h3A: des_s3 = 4'hE;
      8'h3B: des_s3 = 4'h3;
      8'h3C: des_s3 = 4'hB;
      8'h3D: des_s3 = 4'h5;
      8'h3E: des_s3 = 4'h2;
      8'h3F: des_s3 = 4'hC;
      default: des_s3 = 4'h0;
    endcase
  end
endfunction

function [3:0] des_s4;
  input [5:0] in;
  reg [3:0] r;   // row = {b1,b6}
  reg [3:0] c;   // col = b2..b5
  begin
    r = {in[5], in[0]};
    c = in[4:1];
    case ({r, c})
      8'h00: des_s4 = 4'h7;
      8'h01: des_s4 = 4'hD;
      8'h02: des_s4 = 4'hE;
      8'h03: des_s4 = 4'h3;
      8'h04: des_s4 = 4'h0;
      8'h05: des_s4 = 4'h6;
      8'h06: des_s4 = 4'h9;
      8'h07: des_s4 = 4'hA;
      8'h08: des_s4 = 4'h1;
      8'h09: des_s4 = 4'h2;
      8'h0A: des_s4 = 4'h8;
      8'h0B: des_s4 = 4'h5;
      8'h0C: des_s4 = 4'hB;
      8'h0D: des_s4 = 4'hC;
      8'h0E: des_s4 = 4'h4;
      8'h0F: des_s4 = 4'hF;
      8'h10: des_s4 = 4'hD;
      8'h11: des_s4 = 4'h8;
      8'h12: des_s4 = 4'hB;
      8'h13: des_s4 = 4'h5;
      8'h14: des_s4 = 4'h6;
      8'h15: des_s4 = 4'hF;
      8'h16: des_s4 = 4'h0;
      8'h17: des_s4 = 4'h3;
      8'h18: des_s4 = 4'h4;
      8'h19: des_s4 = 4'h7;
      8'h1A: des_s4 = 4'h2;
      8'h1B: des_s4 = 4'hC;
      8'h1C: des_s4 = 4'h1;
      8'h1D: des_s4 = 4'hA;
      8'h1E: des_s4 = 4'hE;
      8'h1F: des_s4 = 4'h9;
      8'h20: des_s4 = 4'hA;
      8'h21: des_s4 = 4'h6;
      8'h22: des_s4 = 4'h9;
      8'h23: des_s4 = 4'h0;
      8'h24: des_s4 = 4'hC;
      8'h25: des_s4 = 4'hB;
      8'h26: des_s4 = 4'h7;
      8'h27: des_s4 = 4'hD;
      8'h28: des_s4 = 4'hF;
      8'h29: des_s4 = 4'h1;
      8'h2A: des_s4 = 4'h3;
      8'h2B: des_s4 = 4'hE;
      8'h2C: des_s4 = 4'h5;
      8'h2D: des_s4 = 4'h2;
      8'h2E: des_s4 = 4'h8;
      8'h2F: des_s4 = 4'h4;
      8'h30: des_s4 = 4'h3;
      8'h31: des_s4 = 4'hF;
      8'h32: des_s4 = 4'h0;
      8'h33: des_s4 = 4'h6;
      8'h34: des_s4 = 4'hA;
      8'h35: des_s4 = 4'h1;
      8'h36: des_s4 = 4'hD;
      8'h37: des_s4 = 4'h8;
      8'h38: des_s4 = 4'h9;
      8'h39: des_s4 = 4'h4;
      8'h3A: des_s4 = 4'h5;
      8'h3B: des_s4 = 4'hB;
      8'h3C: des_s4 = 4'hC;
      8'h3D: des_s4 = 4'h7;
      8'h3E: des_s4 = 4'h2;
      8'h3F: des_s4 = 4'hE;
      default: des_s4 = 4'h0;
    endcase
  end
endfunction

function [3:0] des_s5;
  input [5:0] in;
  reg [3:0] r;   // row = {b1,b6}
  reg [3:0] c;   // col = b2..b5
  begin
    r = {in[5], in[0]};
    c = in[4:1];
    case ({r, c})
      8'h00: des_s5 = 4'h2;
      8'h01: des_s5 = 4'hC;
      8'h02: des_s5 = 4'h4;
      8'h03: des_s5 = 4'h1;
      8'h04: des_s5 = 4'h7;
      8'h05: des_s5 = 4'hA;
      8'h06: des_s5 = 4'hB;
      8'h07: des_s5 = 4'h6;
      8'h08: des_s5 = 4'h8;
      8'h09: des_s5 = 4'h5;
      8'h0A: des_s5 = 4'h3;
      8'h0B: des_s5 = 4'hF;
      8'h0C: des_s5 = 4'hD;
      8'h0D: des_s5 = 4'h0;
      8'h0E: des_s5 = 4'hE;
      8'h0F: des_s5 = 4'h9;
      8'h10: des_s5 = 4'hE;
      8'h11: des_s5 = 4'hB;
      8'h12: des_s5 = 4'h2;
      8'h13: des_s5 = 4'hC;
      8'h14: des_s5 = 4'h4;
      8'h15: des_s5 = 4'h7;
      8'h16: des_s5 = 4'hD;
      8'h17: des_s5 = 4'h1;
      8'h18: des_s5 = 4'h5;
      8'h19: des_s5 = 4'h0;
      8'h1A: des_s5 = 4'hF;
      8'h1B: des_s5 = 4'hA;
      8'h1C: des_s5 = 4'h3;
      8'h1D: des_s5 = 4'h9;
      8'h1E: des_s5 = 4'h8;
      8'h1F: des_s5 = 4'h6;
      8'h20: des_s5 = 4'h4;
      8'h21: des_s5 = 4'h2;
      8'h22: des_s5 = 4'h1;
      8'h23: des_s5 = 4'hB;
      8'h24: des_s5 = 4'hA;
      8'h25: des_s5 = 4'hD;
      8'h26: des_s5 = 4'h7;
      8'h27: des_s5 = 4'h8;
      8'h28: des_s5 = 4'hF;
      8'h29: des_s5 = 4'h9;
      8'h2A: des_s5 = 4'hC;
      8'h2B: des_s5 = 4'h5;
      8'h2C: des_s5 = 4'h6;
      8'h2D: des_s5 = 4'h3;
      8'h2E: des_s5 = 4'h0;
      8'h2F: des_s5 = 4'hE;
      8'h30: des_s5 = 4'hB;
      8'h31: des_s5 = 4'h8;
      8'h32: des_s5 = 4'hC;
      8'h33: des_s5 = 4'h7;
      8'h34: des_s5 = 4'h1;
      8'h35: des_s5 = 4'hE;
      8'h36: des_s5 = 4'h2;
      8'h37: des_s5 = 4'hD;
      8'h38: des_s5 = 4'h6;
      8'h39: des_s5 = 4'hF;
      8'h3A: des_s5 = 4'h0;
      8'h3B: des_s5 = 4'h9;
      8'h3C: des_s5 = 4'hA;
      8'h3D: des_s5 = 4'h4;
      8'h3E: des_s5 = 4'h5;
      8'h3F: des_s5 = 4'h3;
      default: des_s5 = 4'h0;
    endcase
  end
endfunction

function [3:0] des_s6;
  input [5:0] in;
  reg [3:0] r;   // row = {b1,b6}
  reg [3:0] c;   // col = b2..b5
  begin
    r = {in[5], in[0]};
    c = in[4:1];
    case ({r, c})
      8'h00: des_s6 = 4'hC;
      8'h01: des_s6 = 4'h1;
      8'h02: des_s6 = 4'hA;
      8'h03: des_s6 = 4'hF;
      8'h04: des_s6 = 4'h9;
      8'h05: des_s6 = 4'h2;
      8'h06: des_s6 = 4'h6;
      8'h07: des_s6 = 4'h8;
      8'h08: des_s6 = 4'h0;
      8'h09: des_s6 = 4'hD;
      8'h0A: des_s6 = 4'h3;
      8'h0B: des_s6 = 4'h4;
      8'h0C: des_s6 = 4'hE;
      8'h0D: des_s6 = 4'h7;
      8'h0E: des_s6 = 4'h5;
      8'h0F: des_s6 = 4'hB;
      8'h10: des_s6 = 4'hA;
      8'h11: des_s6 = 4'hF;
      8'h12: des_s6 = 4'h4;
      8'h13: des_s6 = 4'h2;
      8'h14: des_s6 = 4'h7;
      8'h15: des_s6 = 4'hC;
      8'h16: des_s6 = 4'h9;
      8'h17: des_s6 = 4'h5;
      8'h18: des_s6 = 4'h6;
      8'h19: des_s6 = 4'h1;
      8'h1A: des_s6 = 4'hD;
      8'h1B: des_s6 = 4'hE;
      8'h1C: des_s6 = 4'h0;
      8'h1D: des_s6 = 4'hB;
      8'h1E: des_s6 = 4'h3;
      8'h1F: des_s6 = 4'h8;
      8'h20: des_s6 = 4'h9;
      8'h21: des_s6 = 4'hE;
      8'h22: des_s6 = 4'hF;
      8'h23: des_s6 = 4'h5;
      8'h24: des_s6 = 4'h2;
      8'h25: des_s6 = 4'h8;
      8'h26: des_s6 = 4'hC;
      8'h27: des_s6 = 4'h3;
      8'h28: des_s6 = 4'h7;
      8'h29: des_s6 = 4'h0;
      8'h2A: des_s6 = 4'h4;
      8'h2B: des_s6 = 4'hA;
      8'h2C: des_s6 = 4'h1;
      8'h2D: des_s6 = 4'hD;
      8'h2E: des_s6 = 4'hB;
      8'h2F: des_s6 = 4'h6;
      8'h30: des_s6 = 4'h4;
      8'h31: des_s6 = 4'h3;
      8'h32: des_s6 = 4'h2;
      8'h33: des_s6 = 4'hC;
      8'h34: des_s6 = 4'h9;
      8'h35: des_s6 = 4'h5;
      8'h36: des_s6 = 4'hF;
      8'h37: des_s6 = 4'hA;
      8'h38: des_s6 = 4'hB;
      8'h39: des_s6 = 4'hE;
      8'h3A: des_s6 = 4'h1;
      8'h3B: des_s6 = 4'h7;
      8'h3C: des_s6 = 4'h6;
      8'h3D: des_s6 = 4'h0;
      8'h3E: des_s6 = 4'h8;
      8'h3F: des_s6 = 4'hD;
      default: des_s6 = 4'h0;
    endcase
  end
endfunction

function [3:0] des_s7;
  input [5:0] in;
  reg [3:0] r;   // row = {b1,b6}
  reg [3:0] c;   // col = b2..b5
  begin
    r = {in[5], in[0]};
    c = in[4:1];
    case ({r, c})
      8'h00: des_s7 = 4'h4;
      8'h01: des_s7 = 4'hB;
      8'h02: des_s7 = 4'h2;
      8'h03: des_s7 = 4'hE;
      8'h04: des_s7 = 4'hF;
      8'h05: des_s7 = 4'h0;
      8'h06: des_s7 = 4'h8;
      8'h07: des_s7 = 4'hD;
      8'h08: des_s7 = 4'h3;
      8'h09: des_s7 = 4'hC;
      8'h0A: des_s7 = 4'h9;
      8'h0B: des_s7 = 4'h7;
      8'h0C: des_s7 = 4'h5;
      8'h0D: des_s7 = 4'hA;
      8'h0E: des_s7 = 4'h6;
      8'h0F: des_s7 = 4'h1;
      8'h10: des_s7 = 4'hD;
      8'h11: des_s7 = 4'h0;
      8'h12: des_s7 = 4'hB;
      8'h13: des_s7 = 4'h7;
      8'h14: des_s7 = 4'h4;
      8'h15: des_s7 = 4'h9;
      8'h16: des_s7 = 4'h1;
      8'h17: des_s7 = 4'hA;
      8'h18: des_s7 = 4'hE;
      8'h19: des_s7 = 4'h3;
      8'h1A: des_s7 = 4'h5;
      8'h1B: des_s7 = 4'hC;
      8'h1C: des_s7 = 4'h2;
      8'h1D: des_s7 = 4'hF;
      8'h1E: des_s7 = 4'h8;
      8'h1F: des_s7 = 4'h6;
      8'h20: des_s7 = 4'h1;
      8'h21: des_s7 = 4'h4;
      8'h22: des_s7 = 4'hB;
      8'h23: des_s7 = 4'hD;
      8'h24: des_s7 = 4'hC;
      8'h25: des_s7 = 4'h3;
      8'h26: des_s7 = 4'h7;
      8'h27: des_s7 = 4'hE;
      8'h28: des_s7 = 4'hA;
      8'h29: des_s7 = 4'hF;
      8'h2A: des_s7 = 4'h6;
      8'h2B: des_s7 = 4'h8;
      8'h2C: des_s7 = 4'h0;
      8'h2D: des_s7 = 4'h5;
      8'h2E: des_s7 = 4'h9;
      8'h2F: des_s7 = 4'h2;
      8'h30: des_s7 = 4'h6;
      8'h31: des_s7 = 4'hB;
      8'h32: des_s7 = 4'hD;
      8'h33: des_s7 = 4'h8;
      8'h34: des_s7 = 4'h1;
      8'h35: des_s7 = 4'h4;
      8'h36: des_s7 = 4'hA;
      8'h37: des_s7 = 4'h7;
      8'h38: des_s7 = 4'h9;
      8'h39: des_s7 = 4'h5;
      8'h3A: des_s7 = 4'h0;
      8'h3B: des_s7 = 4'hF;
      8'h3C: des_s7 = 4'hE;
      8'h3D: des_s7 = 4'h2;
      8'h3E: des_s7 = 4'h3;
      8'h3F: des_s7 = 4'hC;
      default: des_s7 = 4'h0;
    endcase
  end
endfunction

function [3:0] des_s8;
  input [5:0] in;
  reg [3:0] r;   // row = {b1,b6}
  reg [3:0] c;   // col = b2..b5
  begin
    r = {in[5], in[0]};
    c = in[4:1];
    case ({r, c})
      8'h00: des_s8 = 4'hD;
      8'h01: des_s8 = 4'h2;
      8'h02: des_s8 = 4'h8;
      8'h03: des_s8 = 4'h4;
      8'h04: des_s8 = 4'h6;
      8'h05: des_s8 = 4'hF;
      8'h06: des_s8 = 4'hB;
      8'h07: des_s8 = 4'h1;
      8'h08: des_s8 = 4'hA;
      8'h09: des_s8 = 4'h9;
      8'h0A: des_s8 = 4'h3;
      8'h0B: des_s8 = 4'hE;
      8'h0C: des_s8 = 4'h5;
      8'h0D: des_s8 = 4'h0;
      8'h0E: des_s8 = 4'hC;
      8'h0F: des_s8 = 4'h7;
      8'h10: des_s8 = 4'h1;
      8'h11: des_s8 = 4'hF;
      8'h12: des_s8 = 4'hD;
      8'h13: des_s8 = 4'h8;
      8'h14: des_s8 = 4'hA;
      8'h15: des_s8 = 4'h3;
      8'h16: des_s8 = 4'h7;
      8'h17: des_s8 = 4'h4;
      8'h18: des_s8 = 4'hC;
      8'h19: des_s8 = 4'h5;
      8'h1A: des_s8 = 4'h6;
      8'h1B: des_s8 = 4'hB;
      8'h1C: des_s8 = 4'h0;
      8'h1D: des_s8 = 4'hE;
      8'h1E: des_s8 = 4'h9;
      8'h1F: des_s8 = 4'h2;
      8'h20: des_s8 = 4'h7;
      8'h21: des_s8 = 4'hB;
      8'h22: des_s8 = 4'h4;
      8'h23: des_s8 = 4'h1;
      8'h24: des_s8 = 4'h9;
      8'h25: des_s8 = 4'hC;
      8'h26: des_s8 = 4'hE;
      8'h27: des_s8 = 4'h2;
      8'h28: des_s8 = 4'h0;
      8'h29: des_s8 = 4'h6;
      8'h2A: des_s8 = 4'hA;
      8'h2B: des_s8 = 4'hD;
      8'h2C: des_s8 = 4'hF;
      8'h2D: des_s8 = 4'h3;
      8'h2E: des_s8 = 4'h5;
      8'h2F: des_s8 = 4'h8;
      8'h30: des_s8 = 4'h2;
      8'h31: des_s8 = 4'h1;
      8'h32: des_s8 = 4'hE;
      8'h33: des_s8 = 4'h7;
      8'h34: des_s8 = 4'h4;
      8'h35: des_s8 = 4'hA;
      8'h36: des_s8 = 4'h8;
      8'h37: des_s8 = 4'hD;
      8'h38: des_s8 = 4'hF;
      8'h39: des_s8 = 4'hC;
      8'h3A: des_s8 = 4'h9;
      8'h3B: des_s8 = 4'h0;
      8'h3C: des_s8 = 4'h3;
      8'h3D: des_s8 = 4'h5;
      8'h3E: des_s8 = 4'h6;
      8'h3F: des_s8 = 4'hB;
      default: des_s8 = 4'h0;
    endcase
  end
endfunction

