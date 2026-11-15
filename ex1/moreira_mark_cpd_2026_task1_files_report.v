module ffx3_with_logic (clk0,
                  clear0_n,
                  preset4_n,
                  input0,
                  input1,
                  input2,
                  input3,
                  sely,
                  opa,
                  opb,
                  op1,
                  op2,
                  op3,
                  op4
                  );
                  

input clk0;
input clear0_n;
input preset4_n;
input input0;
input input1,input2,input3,sely;

output opa,opb,op1,op2,op3,op4;

wire opa;    
reg opb;

assign opa = ~ (input0 ^ input1);

wire [19:0] Moreira;
assign Moreira = 20'b00000000000000010011;

always @(input2  or input3)
    begin
        opb = ~(input2 & input3);  
    end 


reg op3;
always @(*)
    begin
        if (sely == 1'b1)
            begin
                op3 = op1;
            end
        else
            begin
                op3 = op2;
            end
    end


reg op1;
always @(posedge clk0 or negedge clear0_n)
    begin
        if (clear0_n == 1'b0)
            begin
                op1 <= 1'b0;
            end
        else
            begin
                op1 <= opa;
            end
    end



reg op2;
always @(posedge clk0 or negedge clear0_n)
    begin
        if (clear0_n == 1'b0)
            begin
                op2 <= 1'b0;
            end
        else
            begin
                op2 <= opb;
            end
    end    

reg op4;
always @(posedge clk0 or negedge clear0_n or negedge preset4_n)
   begin
      if (clear0_n == 1'b0)
         begin
            op4 <= 1'b0;
         end
      else if (preset4_n == 1'b0)
         begin
            op4 <= 1'b1;
         end
      else
         begin
            op4 <= op3;
         end         
   end
endmodule



`timescale 1ns/10ps
module ffx3_with_logic_tb();


// Inputs should reg type, outputs should be wire type 
reg tb_clk0;
reg tb_clear0_n;
reg tb_preset4_n;
reg tb_input0;
reg tb_input1,tb_input2,tb_input3,tb_sely;

wire moreira;
wire tb_opa,tb_opb,tb_op1,tb_op2,tb_op3,tb_op4;

ffx3_with_logic ffx3_with_logic_inst0(
.clk0            (tb_clk0),
.clear0_n        (tb_clear0_n),
.preset4_n       (tb_preset4_n),
.input0          (tb_input0),    
.input1          (tb_input1),
.input2          (tb_input2),
.input3          (tb_input3),
.sely            (tb_sely),               
.opa             (tb_opa),
.opb             (tb_opb),
.op1             (tb_op1),
.op2             (tb_op2),
.op3             (tb_op3),
.op4             (tb_op4)
);



initial
   begin
      $dumpfile("ex1_waves.vcd");
      $dumpvars(-1, ffx3_with_logic_tb);
   end

initial
    begin
        $display($time," Mark Moreira");
        $display($time," Starting the clock");
        tb_clk0=1'b1;
        forever #50 tb_clk0=~tb_clk0;
    end

initial
    begin
      $display($time," Reseting the system");
      tb_clear0_n = 1'b1;
      #1 tb_clear0_n = 1'b0;
      #74 tb_clear0_n = 1'b1;
    end

initial
    begin
        tb_preset4_n=1'b1;
        @(posedge tb_clk0);                                                 // Tick_2 
        @(posedge tb_clk0);                                                 // Tick_3
        @(posedge tb_clk0);                                                 // Tick_4
        @(posedge tb_clk0);                                                 // Tick_5
        @(posedge tb_clk0);                                                 // Tick_6
        @(posedge tb_clk0);                                                 // Tick_7
        @(posedge tb_clk0);                                                 // Tick_8
        @(posedge tb_clk0); #25  tb_preset4_n=1'b0; #75 tb_preset4_n=1'b1;  // Tick_9
        @(posedge tb_clk0);                                                 // Tick_10
        @(posedge tb_clk0);                                                 // Tick_11
        
    end


initial
   begin
      $display($time," Starting to Apply Stimulus");
      tb_input0 = 1'b1;
      @(posedge tb_clk0);  #15 tb_input0 = 1'b0;  #25 tb_input0 = 1'b1;    // start of tick2
      @(posedge tb_clk0);  #50 tb_input0 = 1'b0;                           // start of tick3
      @(posedge tb_clk0);                                                  // start of tick4
      @(posedge tb_clk0);                                                  // start of tick5
      @(posedge tb_clk0);  #25 tb_input0 = 1'b1;                           // start of tick6
      @(posedge tb_clk0);  #25 tb_input0 = 1'b0;                           // start of tick7
      @(posedge tb_clk0);  #75 tb_input0 = 1'b1;                           // start of tick8
      @(posedge tb_clk0);  #25 tb_input0 = 1'b0;                           // start of tick9
      @(posedge tb_clk0);                                                  // start of tick10
      @(posedge tb_clk0);                                                  // start of tick11
      $display($time," Finish Application of Stimulus");
      $display($time," Mark Moreira");
      $finish;
   end

initial
   begin
      tb_input1 = 1'b0;     #25 tb_input1=1'b1;
      @(posedge tb_clk0);   #75 tb_input1 = 1'b0;                          // start of tick2
      @(posedge tb_clk0);                                                  // start of tick3
      @(posedge tb_clk0);   #50 tb_input1=1'b1;                            // start of tick4
      @(posedge tb_clk0);   #30 tb_input1 = 1'b0; #45 tb_input1 = 1'b1;    // start of tick5
      @(posedge tb_clk0);   #75 tb_input1 = 1'b0;                          // start of tick6
      @(posedge tb_clk0);                                                  // start of tick7
      @(posedge tb_clk0);   #50 tb_input1=1'b1;                            // start of tick8
      @(posedge tb_clk0);   #50 tb_input1=1'b0;                            // start of tick9
      @(posedge tb_clk0);                                                  // start of tick10
      @(posedge tb_clk0);                                                  // start of tick11
   end
   

initial
   begin
      tb_input2 = 1'b0;     
      @(posedge tb_clk0);   #10 tb_input2 = 1'b1;                           // start of tick2
      @(posedge tb_clk0);                                                   // start of tick3
      @(posedge tb_clk0);   #10 tb_input2 = 1'b0;                           // start of tick4
      @(posedge tb_clk0);   #10 tb_input2 = 1'b1;                           // start of tick5
      @(posedge tb_clk0);   #10 tb_input2 = 1'b0;                           // start of tick6
      @(posedge tb_clk0);                                                   // start of tick7
      @(posedge tb_clk0);                                                   // start of tick8
      @(posedge tb_clk0);   #10 tb_input2 = 1'b1;                           // start of tick9
      @(posedge tb_clk0);   #10 tb_input2 = 1'b0;                           // start of tick10
      @(posedge tb_clk0);                                                   // start of tick11
   end



 initial
   begin
        tb_input3 = 1'b1;
        #10 tb_input3 = 1'b0;       
        @(posedge tb_clk0);   #25 tb_input3 = 1'b1;  #75 tb_input3 = 1'b0;      // start of tick2
        @(posedge tb_clk0);                                                     // start of tick3
        @(posedge tb_clk0);   #25 tb_input3 = 1'b1;                             // start of tick4
        @(posedge tb_clk0);   #10 tb_input3 = 1'b0;  #75 tb_input3 = 1'b1;      // start of tick5
        @(posedge tb_clk0);   #60 tb_input3 = 1'b0;                             // start of tick6
        @(posedge tb_clk0);   #25 tb_input3 = 1'b1;  #70 tb_input3 = 1'b0;      // start of tick7
        @(posedge tb_clk0);   #15 tb_input3 = 1'b1;  #80 tb_input3 = 1'b0;      // start of tick8
        @(posedge tb_clk0);                                                     // start of tick9
        @(posedge tb_clk0);                                                     // start of tick10
        @(posedge tb_clk0);                                                     // start of tick11
   end
   
 initial
   begin
        tb_sely = 1'b0;
        @(posedge tb_clk0);   #25 tb_sely = 1'b1;                             // start of tick2
        @(posedge tb_clk0);   #25 tb_sely = 1'b0;                             // start of tick3
        @(posedge tb_clk0);   #25 tb_sely = 1'b1;   #75 tb_sely = 1'b0;       // start of tick4
        @(posedge tb_clk0);   #50 tb_sely = 1'b1;                             // start of tick5
        @(posedge tb_clk0);   #50 tb_sely = 1'b0;                             // start of tick6
        @(posedge tb_clk0);   #75 tb_sely = 1'b1;                             // start of tick7
        @(posedge tb_clk0);   #75 tb_sely = 1'b0;                             // start of tick8
        @(posedge tb_clk0);                                                   // start of tick9
        @(posedge tb_clk0);                                                   // start of tick10
        @(posedge tb_clk0);                                                   // start of tick11
   end
   

   always @(tb_clk0)
   $display($time," tb_clk0 = %b",tb_clk0);
  

endmodule



VCD info: dumpfile ex1_waves.vcd opened for output.
                   0 Mark Moreira
                   0 Starting the clock
                   0 Reseting the system
                   0 Starting to Apply Stimulus
                   0 tb_clk0 = 1
                  50 tb_clk0 = 0
                 100 tb_clk0 = 1
                 150 tb_clk0 = 0
                 200 tb_clk0 = 1
                 250 tb_clk0 = 0
                 300 tb_clk0 = 1
                 350 tb_clk0 = 0
                 400 tb_clk0 = 1
                 450 tb_clk0 = 0
                 500 tb_clk0 = 1
                 550 tb_clk0 = 0
                 600 tb_clk0 = 1
                 650 tb_clk0 = 0
                 700 tb_clk0 = 1
                 750 tb_clk0 = 0
                 800 tb_clk0 = 1
                 850 tb_clk0 = 0
                 900 tb_clk0 = 1
                 950 tb_clk0 = 0
                1000 tb_clk0 = 1
                1000 Finish Application of Stimulus
                1000 Mark Moreira
ffx3_with_logic_tb.v:89: $finish called at 100000 (10ps)
