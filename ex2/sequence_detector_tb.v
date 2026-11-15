`timescale 1ns/10ps
module sequence_detector_tb();


// Inputs should reg type, outputs should be wire type 
reg tb_sysClk;
reg tb_resetL;
reg tb_sigA;
wire tb_outAH;    
wire tb_q0;
wire tb_q1;
wire tb_q2; 

sequence_detector sequence_detector_inst0(
    .sysClk(tb_sysClk),
    .resetL(tb_resetL),
    .sigA(tb_sigA),
    .outAH(tb_outAH)
);














initial
   begin
      $dumpfile("sequence_detector_waves.vcd");
      $dumpvars(-1, sequence_detector_tb);
   end

initial
    begin
        $display($time," Mark Moreira");
        $display($time," Starting the clock for sequence detector");
        tb_sysClk=1'b1;
        forever #50 tb_sysClk=~tb_sysClk;
    end

initial
    begin
      $display($time," Reseting the system");
      tb_resetL = 1'b1;
      #1 tb_resetL = 1'b0;
      #74 tb_resetL = 1'b1;
    end


//SIG A Stimulus

initial
    begin
        $display($time," Starting to Apply Stimulus");
        tb_sigA = 1'b0;
        @(posedge tb_sysClk);  tb_sigA = 1'b0;                                               // Tick_1
        $display($time," Tick 1"); 
        @(posedge tb_sysClk);  tb_sigA = 1'b1;                                               // Tick_2
        $display($time," Tick 2"); 
        @(posedge tb_sysClk);  tb_sigA = 1'b1;                                               // Tick_3
        $display($time," Tick 3");       
        @(posedge tb_sysClk);  tb_sigA = 1'b0;                                               // Tick_4      
        $display($time," Tick 4"); 
        @(posedge tb_sysClk);  tb_sigA = 1'b1;                                               // Tick_5
        $display($time," Tick 5"); 
        @(posedge tb_sysClk);  tb_sigA = 1'b1;                                               // Tick_6
        $display($time," Tick 6"); 
        @(posedge tb_sysClk);  tb_sigA = 1'b1;                                               // Tick_7
        $display($time," Tick 7"); 
        @(posedge tb_sysClk);  tb_sigA = 1'b0;                                               // Tick_8
        $display($time," Tick 8"); 
        @(posedge tb_sysClk);  tb_sigA = 1'b0;                                               // Tick_9
        $display($time," Tick 9"); 
        @(posedge tb_sysClk);  tb_sigA = 1'b1;                                               // Tick_10
        $display($time," Tick 10"); 
        @(posedge tb_sysClk);  tb_sigA = 1'b1;                                               // Tick_11
        $display($time," Tick 11");         
        @(posedge tb_sysClk);  tb_sigA = 1'b0;                                               // Tick_12
        $display($time," Tick 12"); 
        @(posedge tb_sysClk);  tb_sigA = 1'b1;                                               // Tick_13
        $display($time," Tick 13"); 
        @(posedge tb_sysClk);  tb_sigA = 1'b0;                                               // Tick_14
        $display($time," Tick 14"); 
        @(posedge tb_sysClk);  tb_sigA = 1'b0;                                               // Tick_15
        $display($time," Tick 15"); 
        $display($time," Finish Application of Stimulus");
        $display($time," Mark Moreira");
        $finish;    
    end

endmodule