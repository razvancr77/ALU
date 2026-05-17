`timescale 1ns / 1ps

module tb_impartitor();

  reg clk;
  reg rst;
  reg Begin;
  reg [7:0] inbus;
  
  wire [7:0] outbus;
  wire End;
  wire div_by_zero;

  // Instantierea modulului principal
  restoring_division UUT (
    .clk(clk),
    .rst(rst),
    .Begin(Begin),
    .inbus(inbus),
    .outbus(outbus),
    .End(End),
    .div_by_zero(div_by_zero)
  );

  // Generarea ceasului (perioada de 10ns)
  always #5 clk = ~clk;

  initial begin
    // 1. Initializarea sistemului
    clk = 0;
    rst = 1;
    Begin = 0;
    inbus = 8'd0;

    #20;
    rst = 0;
    #10;

    // ====================================================
    // TEST: 1027 impartit la 32
    // 1027 in binar: High = 4, Low = 3
    // ====================================================
    Begin = 1;         // Comanda de start
    inbus = 8'd32;     // Ciclul 1: Incarca Impartitorul (M = b = 32)

    #10;
    Begin = 0;         // Oprim startul, FSM-ul intern a preluat comanda
    inbus = 8'd4;      // Ciclul 2: Incarca Partea Superioara a deimpartitului (A = 4)

    #10;
    inbus = 8'd3;      // Ciclul 3: Incarca Partea Inferioara a deimpartitului (Q = 3)

    // Asteptam finalizarea impartirii
    wait(End == 1'b1);
    
    // Asteptam 2 cicluri (20ns) pentru a vedea cum ies pe rand Catul si Restul pe outbus
    #20; 

    $stop; // Opreste simularea
  end

endmodule