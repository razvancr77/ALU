`timescale 1ns / 1ps

module AND (
  input [7:0] a,b,
  output [7:0] rez
);
assign rez = a & b;
endmodule

module OR (
  input [7:0] a,b,
  output [7:0] rez
);
assign rez = a | b;
endmodule


module XOR (
  input [7:0] a,b,
  output [7:0] rez
);
assign rez = a ^ b;
endmodule


module LSHIFT (
  input [7:0] a,
  output [7:0] rez
);
assign rez = a << 1;
endmodule


module RSHIFT (
  input [7:0] a,
  output [7:0] rez
);
assign rez = a >> 1;
endmodule


module MUX(
  input [3:0] sel,
  input [7:0] in_add,in_sub,in_mul,in_div,in_and,in_or,in_xor,in_lsh,in_rsh, 
  output [7:0] op
);
localparam Adunare = 4'd0;
localparam Scadere = 4'd1;
localparam Inmultire = 4'd2;
localparam Impartire = 4'd3;
localparam Si = 4'd4;
localparam Sau = 4'd5;
localparam Xor = 4'd6;
localparam Lshift = 4'd7;
localparam Rshift = 4'd8;

assign op = (sel == Adunare)   ? in_add :
              (sel == Scadere)   ? in_sub :
              (sel == Inmultire) ? in_mul :
              (sel == Impartire) ? in_div :
              (sel == Si)        ? in_and :
              (sel == Sau)       ? in_or :
              (sel == Xor)       ? in_xor :
              (sel == Lshift)    ? in_lsh :
              (sel == Rshift)    ? in_rsh : 
              8'd0; //default
endmodule