`timescale 1ns / 1ps

module ALU_testbench;

  // Semnale de intrare
  reg [7:0] a, b;
  reg [3:0] opcode;
  reg clk, rst, Start;

  // Semnale de iesire
  wire [7:0] result;
  wire Stop;
  wire ZERO, NEG, OVFL;

  // Instantierea DUT
  ALU dut_inst (
    .a(a),
    .b(b),
    .opcode(opcode),
    .clk(clk),
    .rst(rst),
    .Start(Start),
    .result(result),
    .Stop(Stop),
    .ZERO(ZERO),
    .NEG(NEG),
    .OVFL(OVFL)
  );

  // Generarea semnalului de ceas (Perioada de 10ns)
  always #5 clk = ~clk;

  initial begin
    // Initializare
    clk = 0;
    rst = 0; 
    Start = 0;
    a = 8'd0; 
    b = 8'd0; 
    opcode = 4'd0;

    // Reset sistem
    #5 rst = 1;
    #10 rst = 0;
    #10;

    // --- TESTARE OPERATII COMBINATIONALE ---
    
    // 1. Adunare (opcode = 0)
    a = 8'd15; b = 8'd10; opcode = 4'd0; 
    #20; 

    // 2. Scadere (opcode = 1)
    a = 8'd20; b = 8'd5; opcode = 4'd1;  
    #20;

    // --- TESTARE OPERATII SECVENTIALE ---
    
    // 3. Inmultire (opcode = 2)
    a = 8'd6; b = 8'd4; opcode = 4'd2;   
    Start = 1;          
    #10 Start = 0;      
    wait(Stop == 1);
    #20;

    // 4. Impartire 16-biti: 1027 / 32 (opcode = 3)
    #10;
    b = 8'd32;          // Impartitorul (ajunge in M in primul ciclu)
    a = 8'd4;           // Partea superioara din 1027 (ajunge in A in al 2-lea ciclu)
    opcode = 4'd3;  
    Start = 1;
    
     #10;               // Asteptam sa treaca primul ciclu (s-a citit b)
    Start = 0;          // Putem lasa Start jos
    
    #10;                // Asteptam sa treaca al doilea ciclu (s-a citit primul a)
    a = 8'd3;           // ACUM schimbam 'a' cu Partea inferioara din 1027 pentru Ciclul 3
    
    wait(Stop == 1);    // Asteptam rezultatul
    #20;                // Lasam un decalaj pe forma de unda pentru a vedea clar Catul urmat de Rest

    $stop; 
  end

endmodule