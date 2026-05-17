module parallel_adder(
  input [7:0] a, b,
  input carry_in,
  output [7:0] sum
);
assign sum = a + b + carry_in;
endmodule

module control_unit(
  input clock, start, q0, count7, reset,
  output reg stop,
  output reg [6:0] c
);

localparam S_BEGIN = 4'd0;
localparam S_INPUT = 4'd1;
localparam S_TEST1 = 4'd2;
localparam S_ADD = 4'd3;
localparam S_RSHIFT = 4'd4;
localparam S_TEST2 = 4'd6;
localparam S_TEST3 = 4'd7;
localparam S_CORRECTION = 4'd8;
localparam S_OUTPUT_A = 4'd9;
localparam S_OUTPUT_Q = 4'd10;
localparam S_END = 4'd11;

reg [3:0] state_reg, state_nxt;

always @(*) begin
  state_nxt = state_reg;
  c = 7'b0;
  stop = 1'b0;
  
  case(state_reg) 
    S_BEGIN : begin
      if (start == 1'b1) begin
        c[0] = 1'b1;
        state_nxt = S_INPUT;
      end else begin
        state_nxt = S_BEGIN; 
      end
    end
    S_INPUT : begin
      c[1] = 1'b1;
      state_nxt = S_TEST1;
    end 
    S_TEST1 : if(!q0) state_nxt = S_RSHIFT; else state_nxt = S_ADD;
    S_ADD : begin
      c[2] = 1'b1;
      state_nxt = S_RSHIFT;
    end
    S_RSHIFT : begin
      c[3] = 1'b1;
      state_nxt = S_TEST2;
    end
    S_TEST2 : if(count7 != 1) state_nxt = S_TEST1; else state_nxt = S_TEST3;
    S_TEST3 : if(!q0) state_nxt = S_OUTPUT_A; else state_nxt = S_CORRECTION;
    S_CORRECTION : begin
      c[2] = 1'b1;
      c[4] = 1'b1;
      state_nxt = S_OUTPUT_A;
    end
    S_OUTPUT_A : begin
      c[5] = 1'b1;
      state_nxt = S_OUTPUT_Q;
    end
    S_OUTPUT_Q : begin
      c[6] = 1'b1;
      state_nxt = S_END;
    end
    S_END : begin
      stop = 1'b1;
      state_nxt = S_BEGIN;
    end
    default: state_nxt = S_BEGIN;
  endcase
end

always @(posedge clock, posedge reset) begin
  if(reset) state_reg <= S_BEGIN; 
  else state_reg <= state_nxt;
end

endmodule

module robertson_multiplier (
    input clk,             
    input rst,             
    input Begin,      
    input [7:0] inbus,     
    output reg [7:0] outbus, 
    output reg End    
);

reg [7:0] A, M, Q;
reg [2:0] COUNT;
reg F;

wire [6:0] ctrl;
wire q0;
wire m7;
wire END;
wire [7:0] adder_sum;
wire count7;
wire [7:0] termen2;
 
assign termen2 = {8{ctrl[4]}} ^ M;
assign count7 = COUNT[0] & COUNT[1] & COUNT[2];
assign q0 = Q[0];
assign m7 = M[7];

parallel_adder ADDER(
  .a(A),
  .b(termen2),
  .carry_in(ctrl[4]),
  .sum(adder_sum)
);

control_unit CU(
  .clock(clk),
  .start(Begin),
  .q0(q0),
  .count7(count7),
  .reset(rst),
  .stop(END),
  .c(ctrl)
);
 
always @(posedge clk, posedge rst) begin
   if(rst) begin
     A <= 8'd0;
     Q <= 8'd0;
     M <= 8'd0; 
     COUNT <= 3'd0;
     End <= 1'b0;
     F <= 1'b0;
   end else begin
     if(ctrl[0]) begin
        A <= 8'd0;
        COUNT <= 3'd0;
        F <= 1'b0;
        M <= inbus;
     end
     
     if(ctrl[1]) begin
       Q <= inbus;
     end
     
     if(ctrl[2]) begin
       A <= adder_sum;
       if(ctrl[4]) Q[0] <= 1'b0;
       else F <= F | (q0 & m7);
     end
     
     if(ctrl[3]) begin 
       A <= {F, A[7:1]};
       Q <= {A[0], Q[7:1]};
       COUNT <= COUNT + 1'b1;
     end
     //shiftarea in plus pentru numere intregi
     if(ctrl[5]) begin
       outbus <= {A[7], A[7:1]}; 
     end

     if(ctrl[6]) begin
       outbus <= {A[0], Q[7:1]}; 
     end
     
     End <= END;
 end
 end
 
endmodule