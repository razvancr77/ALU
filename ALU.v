module ALU(
  input [7:0] a, b,
  input [3:0] opcode,
  input clk, rst, Start,
  output [7:0] result,
  output Stop,
  output ZERO, NEG, OVFL
);

wire [7:0] rez_add, rez_sub, rez_mul, rez_div, rez_and, rez_or, rez_xor, rez_lsh, rez_rsh;
wire [7:0] b_inv;
assign b_inv = ~b;

reg [7:0] inbus_comun; // Magistrala pe care vom pune pe rand a si b
reg begin_semnal;      // Semnalul Begin comun pentru ambele operatii

wire begin_mul = (opcode == 4'd2) ? begin_semnal : 1'b0;
wire begin_div = (opcode == 4'd3) ? begin_semnal : 1'b0;

//instantierea

AND si(
  .a(a),
  .b(b),
  .rez(rez_and)
);

OR sau(
  .a(a),
  .b(b),
  .rez(rez_or)
);

XOR inst_xor(
  .a(a),
  .b(b),
  .rez(rez_xor)
);

LSHIFT ls(
  .a(a),
  .rez(rez_lsh)
);

RSHIFT rs(
  .a(a),
  .rez(rez_rsh)
);

MUX mux(
  .sel(opcode),
  .in_add(rez_add),
  .in_sub(rez_sub),
  .in_mul(rez_mul),
  .in_div(rez_div),
  .in_and(rez_and),
  .in_or(rez_or),
  .in_xor(rez_xor),
  .in_lsh(rez_lsh),
  .in_rsh(rez_rsh),
  .op(result)
);

parallel_adder ADDER(
  .a(a),
  .b(b),
  .carry_in(1'b0),
  .sum(rez_add)
);

parallel_adder SUBSTR(
  .a(a),
  .b(b_inv),
  .carry_in(1'b1),
  .sum(rez_sub)
);

//facem ALU sa dea in 2 cicli de ceas cei 2 operanzi pe magistrala comuna
localparam STARE0 = 2'b00;
localparam STARE1 = 2'b01;
localparam STARE2 = 2'b10;
localparam STARE3 = 2'b11;
reg [1:0] state_nxt, state_reg;

always @(posedge clk or posedge rst) begin
  if (rst) 
    state_reg <= STARE0;
  else 
    state_reg <= state_nxt; 
end

always@(*) begin
  state_nxt = state_reg;
  inbus_comun = 8'd0; 
  begin_semnal = 1'b0; 
  
  case(state_reg) 
    STARE0 : begin
      if(Start) begin
        inbus_comun = b;     // CICLUL 1: Trimitem Impartitorul (ajunge in M)
        begin_semnal = 1'b1;
        state_nxt = STARE1;
      end
    end
    STARE1 : begin
      inbus_comun = a;    // CICLUL 2: Trimitem Deimpartit Partea High (ajunge in A) / pt inmultire ajunge in Q
      state_nxt = STARE2;
    end
    STARE2 : begin
      inbus_comun = a;
      // CICLUL 3: Trimitem Deimpartit Partea Low (ajunge in Q).
      // 'a' trebuie sa isi schimbe valoarea in testbench
      begin_semnal = 1'b0;
      state_nxt = STARE3;
    end
    STARE3 : begin
    if(!Start) state_nxt = STARE0; // Conditia de deblocare a FSM-ului
    end
    default: state_nxt = STARE0;
  endcase
end

//inmultitorul instantiat
wire end_mul;

robertson_multiplier MULTIPL(
  .clk(clk),
  .rst(rst),
  .inbus(inbus_comun),
  .outbus(rez_mul),
  .Begin(begin_mul),
  .End(end_mul)
);

//impartitorul instantiat
wire end_div;

restoring_division DIVIDER(
  .clk(clk),
  .rst(rst),
  .inbus(inbus_comun),
  .outbus(rez_div),
  .Begin(begin_div),
  .End(end_div),
  .div_by_zero()
);

//flagurile
assign ZERO = (result == 8'd0);
assign NEG = result[7];
assign Stop = (opcode == 4'd2) ? end_mul :  // Daca am cerut Inmultire, Stop asculta doar de inmultitor
              (opcode == 4'd3) ? end_div :  // Daca am cerut Impartire, Stop asculta doar de impartitor
              1'b1;          // Daca cerem Adunare, OR, etc., rezultatul e gata instant in acelasi ciclu, deci Stop e 1 mereu.

// Calculul dep??irii locale pentru opera?iile aritmetice
wire ovfl_add = (a[7] == b[7]) && (rez_add[7] != a[7]);
wire ovfl_sub = (a[7] == b_inv[7]) && (rez_sub[7] != a[7]);

// Multiplexarea flag-ului OVFL pe baza opcode-ului
assign OVFL = (opcode == 4'd0) ? ovfl_add :
              (opcode == 4'd1) ? ovfl_sub : 
              1'b0;
            
endmodule
