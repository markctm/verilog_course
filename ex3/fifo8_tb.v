`timescale 100ps/1ps

module fifo8_tb();

reg tb_sysClk;
reg tb_resetL;
reg tb_rxByteAvailH;
reg tb_getNextByteH;
reg [7:0] tb_rxByte;

wire tb_rxAckH;
wire tb_fifoNotEmptyH;
wire tb_fifoFullH;
wire tb_fifoGTHalfFullH;
wire [7:0] tb_rxData;

fifo8 fifo8_inst0 (
   .clk(tb_sysClk),
   .resetL(tb_resetL),
   .rxByteAvailH(tb_rxByteAvailH),
   .getNextByteH(tb_getNextByteH),
   .rxByte(tb_rxByte),
   .rxAckH(tb_rxAckH),
   .fifoNotEmptyH(tb_fifoNotEmptyH),
   .fifoFullH(tb_fifoFullH),
   .fifoGTHalfFullH(tb_fifoGTHalfFullH),
   .rxData(tb_rxData)
);

initial begin
   $dumpfile("fifo8_waves.vcd");
   $dumpvars(0, fifo8_tb);
end

initial begin
   tb_sysClk = 1'b0;
   forever #5 tb_sysClk = ~tb_sysClk;
end

initial begin
   tb_resetL = 1'b0;
   tb_rxByteAvailH = 1'b0;
   tb_getNextByteH = 1'b0;
   tb_rxByte = 8'h00;

   

   $display($time, " Starting to apply stimulus");

   @(negedge tb_sysClk);
   tb_rxByteAvailH = 1'b1;
   tb_rxByte = 8'h01;
   @(posedge tb_sysClk);
   #1;
   if (tb_rxAckH) $display("Accepted: 01");

   @(negedge tb_sysClk);
   tb_rxByte = 8'h02;
   @(posedge tb_sysClk);
   #1;
   if (tb_rxAckH) $display("Accepted: 02");

   @(negedge tb_sysClk);
   tb_rxByte = 8'h03;
   @(posedge tb_sysClk);
   #1;
   if (tb_rxAckH) $display("Accepted: 03");

   @(negedge tb_sysClk);
   tb_rxByteAvailH = 1'b0;
   tb_rxByte = 8'h00;
   @(posedge tb_sysClk);
   #1;

   tb_getNextByteH = 1'b1;
   @(posedge tb_sysClk);
   #1;
   $display("Read 1 = %h", tb_rxData);

   @(posedge tb_sysClk);
   #1;
   $display("Read 2 = %h", tb_rxData);

   @(posedge tb_sysClk);
   #1;
   $display("Read 3 = %h", tb_rxData);

   tb_getNextByteH = 1'b0;

   #20 $finish;
end

endmodule
