// ==========================================
// PART 1: DESIGN RTL
// ==========================================


module sequence_detector (sysClk,
                  resetL,
                  sigA,
                  outAH,
                  );
                  

// Module  Input and Output Declaration 
input sysClk;
input resetL;
input sigA;
output outAH;


wire opa;    
wire opb;
wire opc;
wire outAH;

wire s0, s1, s2, s3, s4, s5, s6;
wire s0_t, s1_t, s2_t, s3_t, s4_t, s5_t, s6_t;
wire s2_f, s3_f, s4_f, s5_f, s6_f;



reg [2:0] fsmState;
// STATE DECODE 

assign s0 = (~fsmState[0] & ~fsmState[1] & ~fsmState[2]);
assign s1 = ( fsmState[0] & ~fsmState[1] & ~fsmState[2]);
assign s2 = (~fsmState[0] &  fsmState[1] & ~fsmState[2]);
assign s3 = ( fsmState[0] &  fsmState[1] & ~fsmState[2]);
assign s4 = (~fsmState[0] & ~fsmState[1] &  fsmState[2]);
assign s5 = ( fsmState[0] & ~fsmState[1] &  fsmState[2]);
assign s6 = (~fsmState[0] &  fsmState[1] &  fsmState[2]);

// TRANSITION CONDITIONS "T" AND "F"

// TRANSITION CONDITIONS FOR "T" (TRUE)
assign s0_t = (s0 & ~sigA);
assign s1_t = (s1 & sigA );
assign s2_t = (s2 & sigA);
assign s3_t = (s3 & sigA);
assign s4_t = (s4 & ~sigA);
assign s5_t = (s5 & ~sigA);
assign s6_t = (s6 & ~sigA);


// TRANSITION CONDITIONS FOR "F" (FALSE)
assign s1_f = (s1 & ~sigA);
assign s2_f = (s2 & ~sigA);
assign s3_f = (s3 & ~sigA);
assign s5_f = (s5 & sigA);
assign s6_f = (s6 & sigA);

assign opa = (s0_t | s2_t | s4_t | s6_t | s1_f |s2_f |s3_f );
assign opb = (s1_t | s2_t | s5_t | s5_f | s6_f );
assign opc = (s3_t | s4_t | s5_t );


assign outAH = s6;

//FLIP FLOP FOR Q0

always @(posedge sysClk or negedge resetL)
    begin
        if (resetL == 1'b0)
            begin
                fsmState[0] <= 1'b0;
            end
        else
            begin
                fsmState[0] <= opa;
            end
    end

//FLIP FLOP FOR Q1

always @(posedge sysClk or negedge resetL)
    begin
        if (resetL == 1'b0)
            begin
                fsmState[1] <= 1'b0;
            end
        else
            begin
                fsmState[1] <= opb;
            end
    end

//FLIP FLOP FOR Q2

always @(posedge sysClk or negedge resetL)
    begin
        if (resetL == 1'b0)
            begin
                fsmState[2] <= 1'b0;
            end
        else
            begin
                fsmState[2] <= opc;
            end
    end



endmodule


// ==========================================
// PART 2: TESTBENCH
// ==========================================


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


/* ==========================================
PART 3: CONSOLE OUTPUT
==========================================
your console text here
*/
/*
VCD info: dumpfile sequence_detector_waves.vcd opened for output.
                   0 Mark Moreira
                   0 Starting the clock for sequence detector
                   0 Reseting the system
                   0 Starting to Apply Stimulus
                 100 Tick 1
                 200 Tick 2
                 300 Tick 3
                 400 Tick 4
                 500 Tick 5
                 600 Tick 6
                 700 Tick 7
                 800 Tick 8
                 900 Tick 9
                1000 Tick 10
                1100 Tick 11
                1200 Tick 12
                1300 Tick 13
                1400 Tick 14
                1500 Tick 15
                1500 Finish Application of Stimulus
                1500 Mark Moreira
sequence_detector_tb.v:84: $finish called at 150000 (10ps)
*/