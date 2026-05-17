`timescale 1ns / 1ps

module tb_robertson();

  // Declararea semnalelor interne pentru a stimula modulul
  reg clk;
  reg rst;
  reg Begin;
  reg [7:0] inbus;
  
  // Fire pentru a citi ce scoate modulul
  wire [7:0] outbus;
  wire End;

  // Instantierea modulului tau (Unit Under Test)
  robertson_multiplier UUT (
    .clk(clk),
    .rst(rst),
    .Begin(Begin),
    .inbus(inbus),
    .outbus(outbus),
    .End(End)
  );

  // Generarea ceasului: perioada de 10ns (isi schimba starea la fiecare 5ns)
  always #5 clk = ~clk;

  // Blocul de test (se executa o singura data la pornire)
  initial begin
    // 1. Initializarea semnalelor
    clk = 0;
    rst = 1;
    Begin = 0;
    inbus = 8'd0;

    // 2. Asteptam 20ns si oprim resetul
    #20;
    rst = 0;

    // ----------------------------------------------------
    // 3. INCEPEM INMULTIREA: 5 * (-3)
    // ----------------------------------------------------
    #10;
    Begin = 1;          // Dam comanda de incepere
    inbus = 8'd5;       // Punem 5 pe inbus. Hardware-ul il va citi in M.

    #10;                // Asteptam 10ns (un front de ceas)
    inbus = -8'd3;      // Punem -3 pe inbus. Hardware-ul il va citi in Q.

    #10;
    Begin = 0;          // Oprim comanda Begin, modulul si-a luat datele
    
    // 4. Lasam hardware-ul sa lucreze. Asteptam pana cand semnalizeaza finalul.
    wait(End == 1'b1);
    
    // 5. Asteptam putin sa vedem rezultatul clar pe grafic si oprim simularea
    #20;
    $stop; 
  end

endmodule