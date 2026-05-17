module parallel_adder_9bits (
  input [8:0] a, b,
  input carry_in,
  output [8:0] z
);
assign z = a + b + carry_in;
endmodule

module control_unit_div (
  input BEGIN, CLK, RESET, a8, m_is_0, count7,
  output reg STOP,
  output reg [10:0] c
);

localparam S_BEGIN = 4'd0;
localparam S_LOAD_A = 4'd1;
localparam S_LOAD_Q = 4'd2;
localparam S_CHECK_0 = 4'd3;
localparam S_LSHIFT = 4'd4;
localparam S_SUB = 4'd5;
localparam S_TEST = 4'd6;
localparam S_RESTORE = 4'd7;
localparam S_SET_Q0 = 4'd8;
localparam S_INC_COUNT = 4'd9;
localparam S_OUT_A = 4'd10;
localparam S_OUT_Q = 4'd11;
localparam S_END = 4'd12;

reg [3:0] state_reg, state_nxt;

always@(*) begin
  c = 11'd0;
  STOP = 1'b0;
  state_nxt = state_reg;
  
  case (state_reg) 
    S_BEGIN : begin
      if(BEGIN) begin
        state_nxt = S_LOAD_A;
        c[0] = 1'b1;
      end
      else state_nxt = S_BEGIN; 
    end
    S_LOAD_A : begin
      state_nxt = S_LOAD_Q;
      c[1] = 1'b1;
    end
    S_LOAD_Q : begin
      state_nxt = S_CHECK_0;
      c[2] = 1'b1;
    end
    S_CHECK_0 : begin
      if(m_is_0) begin
        state_nxt = S_END;
        c[10] = 1'b1;
      end
      else begin
        state_nxt = S_LSHIFT;
      end
    end
    S_LSHIFT : begin
      state_nxt = S_SUB;
      c[3] = 1'b1;
    end
    S_SUB : begin
      state_nxt = S_TEST;
      c[4] = 1'b1;
    end
    S_TEST : begin
      if(a8) begin
        state_nxt = S_RESTORE;
      end
      else begin
        state_nxt = S_SET_Q0;
      end
    end
    S_RESTORE : begin
      state_nxt = S_INC_COUNT;
      c[5] = 1'b1;
    end
    S_SET_Q0 : begin
      c[6] = 1'b1;
      state_nxt = S_INC_COUNT;  
    end
    S_INC_COUNT : begin
      c[7] = 1'b1;
      if(count7) state_nxt = S_OUT_Q;
      else state_nxt = S_LSHIFT;
    end
    S_OUT_Q : begin
      c[8] = 1'b1;
      state_nxt = S_OUT_A;
    end
    S_OUT_A : begin
      c[9] = 1'b1;
      state_nxt = S_END;
    end
    S_END : begin
      STOP = 1'b1;
      state_nxt = S_BEGIN;
    end
    default : state_nxt = S_BEGIN;
    endcase
  end
  
  always@(posedge CLK, posedge RESET) begin
    if(RESET) state_reg <= S_BEGIN;
    else state_reg <= state_nxt;
  end
endmodule

module restoring_division (
  input clk, rst, Begin,
  input [7:0] inbus, 
  output reg [7:0] outbus,
  output reg End, div_by_zero
);

reg [8:0] A;
reg [7:0] Q, M;
reg [2:0] COUNT;

wire [10:0] ctrl;
wire a8 = A[8];
wire m_is_zero = (M == 8'd0);
wire count7 = (COUNT == 3'b111);
wire Stop;
wire [8:0] adder_sum;

wire [8:0] term_B = ctrl[4] ? {1'b1, ~M} : {1'b0, M};
wire cin = ctrl[4];

parallel_adder_9bits Adder (
  .a(A),
  .b(term_B),
  .carry_in(cin),
  .z(adder_sum)
);

control_unit_div CU (
  .BEGIN(Begin),
  .CLK(clk),
  .RESET(rst),
  .a8(a8),
  .m_is_0(m_is_zero),
  .count7(count7),
  .STOP(Stop),
  .c(ctrl)
);

always@(posedge clk, posedge rst) begin
  if(rst) begin
    A <= 9'd0;
    Q <= 8'd0;
    M <= 8'd0;
    COUNT <= 3'd0;
    End <= 1'b0;
    div_by_zero <= 1'b0;
    outbus <= 8'd0;
  end
  else begin 
    if(ctrl[0]) M <= inbus;
    if(ctrl[1]) A <= {1'b0, inbus};
    if(ctrl[2]) Q <= inbus;
      
    if(ctrl[10]) div_by_zero <= 1'b1;
      
    if(ctrl[3]) begin
      A <= {A[7:0], Q[7]};
      Q <= {Q[6:0], 1'b0};
    end
    
    if(ctrl[4] || ctrl[5]) A <= adder_sum;
      
    if(ctrl[6]) Q[0] <= 1'b1;
      
    if(ctrl[7]) COUNT <= COUNT + 1'b1;
      
    if(ctrl[8]) outbus <= Q;
    if(ctrl[9]) outbus <= A[7:0];
    
    End <= Stop;
  end
end

endmodule