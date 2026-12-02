// ==========================================
// PART 1: DESIGN RTL
// ==========================================
module fifo8 (
input clk, resetL, rxByteAvailH, getNextByteH,
input [7:0] rxByte,
output  rxAckH,
output  fifoNotEmptyH, fifoFullH, fifoGTHalfFullH,
output reg [7:0] rxData
);



wire [35:0] Mark_Moreira;
assign Mark_Moreira = 36'hA00087137;



// DECLARATION wrAddr and rdAddr for FIFO addressing

reg [2:0] wrAddr;
reg [2:0] rdAddr;


//Write Combinational Logic 
wire increment = (rxByteAvailH == 1'b1 && getNextByteH == 1'b0 && fifoFullH == 1'b0) || (rxByteAvailH == 1'b1 && getNextByteH == 1'b1);

//Write Enable Signal
wire writeEnH = (rxByteAvailH == 1'b1 && getNextByteH == 1'b0 && fifoFullH == 1'b0) || (rxByteAvailH == 1'b1 && getNextByteH == 1'b1);

// Read Combinational Logic 
wire decrement = (rxByteAvailH == 1'b0 && getNextByteH == 1'b1) || (rxByteAvailH == 1'b1 && getNextByteH == 1'b1);


// Load Signals for FIFO Write Operations

wire load0=   (~wrAddr[0] &  ~wrAddr[1] &  ~wrAddr[2] & writeEnH);
wire load1 =  (wrAddr[0]  &  ~wrAddr[1] &  ~wrAddr[2] & writeEnH);
wire load2 =  (~wrAddr[0] &   wrAddr[1] &  ~wrAddr[2] & writeEnH);
wire load3 =  (wrAddr[0]  &  wrAddr[1]  & ~wrAddr[2]  & writeEnH);
wire load4 =  (~wrAddr[0] &  ~wrAddr[1] &  wrAddr[2]  & writeEnH);
wire load5 =  (wrAddr[0]  &  ~wrAddr[1] &  wrAddr[2]  & writeEnH);
wire load6 =  (~wrAddr[0] &  wrAddr[1]  &  wrAddr[2]  & writeEnH);
wire load7 =  (wrAddr[0]  &  wrAddr[1]  &  wrAddr[2]  & writeEnH);


// combinational logic for FIFO status signals and Ack

assign fifoNotEmptyH = (fifoCount > 0) ? 1'b1 : 1'b0; 
assign fifoGTHalfFullH = (fifoCount >= 4) ? 1'b1 : 1'b0;
assign fifoFullH = (fifoCount > 7) ? 1'b1 : 1'b0;
assign rxAckH = (rxByteAvailH == 1'b1 && getNextByteH == 1'b0 && fifoFullH == 1'b0)  ||
                (rxByteAvailH == 1'b1 && getNextByteH == 1'b1);



reg [3:0] fifoCount;
reg [7:0] byte0;
reg [7:0] byte1;
reg [7:0] byte2;
reg [7:0] byte3;
reg [7:0] byte4;
reg [7:0] byte5;
reg [7:0] byte6;
reg [7:0] byte7;

always @(posedge clk or negedge resetL)
begin
    if (resetL == 1'b0)
        begin
            fifoCount <= 0;
            wrAddr <= 3'b000;
            rdAddr <= 3'b000;

            byte0 <= 8'd0;
            byte1 <= 8'd0;
            byte2 <= 8'd0;
            byte3 <= 8'd0;
            byte4 <= 8'd0;
            byte5 <= 8'd0;
            byte6 <= 8'd0;
            byte7 <= 8'd0;

        end
    else
        begin  
           if (increment == 1'b1 && decrement == 1'b0)
               begin

                    case (wrAddr)
                        3'b000: byte0 <= rxByte;
                        3'b001: byte1 <= rxByte;
                        3'b010: byte2 <= rxByte;
                        3'b011: byte3 <= rxByte;
                        3'b100: byte4 <= rxByte;
                        3'b101: byte5 <= rxByte;
                        3'b110: byte6 <= rxByte;
                        3'b111: byte7 <= rxByte;
                    endcase               
                   
                   wrAddr <= wrAddr + 1;
                   fifoCount <= fifoCount + 1;
                  
               end
           else if (increment == 1'b0 && decrement == 1'b1)
               begin
                   fifoCount <= fifoCount - 1;
                   rdAddr <= rdAddr + 1;
               end
   
           else if (increment == 1'b1 && decrement == 1'b1)
               begin
                
                    case (wrAddr)
                        3'b000: byte0 <= rxByte;
                        3'b001: byte1 <= rxByte;
                        3'b010: byte2 <= rxByte;
                        3'b011: byte3 <= rxByte;
                        3'b100: byte4 <= rxByte;
                        3'b101: byte5 <= rxByte;
                        3'b110: byte6 <= rxByte;
                        3'b111: byte7 <= rxByte;
                    endcase  

                    wrAddr <= wrAddr + 1;
                    rdAddr <= rdAddr + 1;


               end

        end    
            
end


// mux for reading the correct byte based on rdAddr
always @(*)
begin
        case(rdAddr)
            3'b000: rxData = byte0;
            3'b001: rxData = byte1;
            3'b010: rxData = byte2;
            3'b011: rxData = byte3;
            3'b100: rxData = byte4;
            3'b101: rxData = byte5;
            3'b110: rxData = byte6;
            3'b111: rxData = byte7;
        endcase  

end

endmodule
// ==========================================
// PART 2: TESTBENCH
// ==========================================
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
   tb_sysClk = 1'b1;
   forever #50 tb_sysClk = ~tb_sysClk;
end



reg [7:0] test_bytes [0:15];
initial begin
    test_bytes[0] = 8'h01;
    test_bytes[1] = 8'h02;
    test_bytes[2] = 8'h03;
    test_bytes[3] = 8'h04;
    test_bytes[4] = 8'h05;
    test_bytes[5] = 8'h06;
    test_bytes[6] = 8'h07;
    test_bytes[7] = 8'h08;
    test_bytes[8] = 8'h09;
    test_bytes[9] = 8'h0A;
    test_bytes[10] = 8'h0B;
    test_bytes[11] = 8'h0C;
    test_bytes[12] = 8'h0D;
    test_bytes[13] = 8'h0E;
    test_bytes[14] = 8'h0F;
    test_bytes[15] = 8'h10;
    test_bytes[16] = 8'h11;
end


integer tick_count;
integer tx_idx;
integer rejected_count;

initial begin
    // Initial conditions
    tb_resetL = 1'b0;
    tb_rxByteAvailH = 1'b0;
    tb_getNextByteH = 1'b0;
    tb_rxByte = 8'h00;
    tx_idx = 0;
    rejected_count = 0;

    // reset
    #5
    tb_resetL = 1'b1;

    // run 16 ticks
    for (tick_count = 0; tick_count < 17; tick_count = tick_count + 1) begin
        // 1) advance to clock edge
        @(posedge tb_sysClk);

        // 2) drive inputs AFTER posedge
        #1;
        tb_rxByteAvailH = (tick_count < 13);
        tb_rxByte = test_bytes[tx_idx];
        tb_getNextByteH = ((tick_count >= 10) && (tick_count < 14) && tb_fifoNotEmptyH);

        // 3) read combinational ack in same tick
        #1;
        if (tb_rxByteAvailH) begin
            if (tb_rxAckH) begin
                $display("Accepted: %h (tick=%0d)", tb_rxByte, tick_count);
                tx_idx = tx_idx + 1;
            end else begin
                $display("Rejected: %h (tick=%0d)", tb_rxByte, tick_count);
                rejected_count = rejected_count + 1;
            end
        end
           
        
        if (tb_getNextByteH || tb_fifoFullH || tb_fifoNotEmptyH || tb_fifoGTHalfFullH) begin
            
            if (tb_getNextByteH) begin
                $display("Reading next byte at tick=%0d, data=%h", tick_count, tb_rxData);
            end
            $display("***** FIFO STATUS *****");
            $display("tick=%0d read=%b full=%b notEmpty=%b halfFull=%b",
                    tick_count,
                    tb_getNextByteH,
                    tb_fifoFullH,
                    tb_fifoNotEmptyH,
                    tb_fifoGTHalfFullH,
                    );
            $display("**********************");
        end


    end

    $display($time, " Finish Application of Stimulus");
    $finish;
end



endmodule
/* ==========================================
PART 3: CONSOLE OUTPUT
==========================================
VCD info: dumpfile fifo8_waves.vcd opened for output.
Accepted: 01 (tick=0)
Accepted: 02 (tick=1)
***** FIFO STATUS *****
tick=1 read=0 full=0 notEmpty=1 halfFull=0 
**********************
Accepted: 03 (tick=2)
***** FIFO STATUS *****
tick=2 read=0 full=0 notEmpty=1 halfFull=0 
**********************
Accepted: 04 (tick=3)
***** FIFO STATUS *****
tick=3 read=0 full=0 notEmpty=1 halfFull=0 
**********************
Accepted: 05 (tick=4)
***** FIFO STATUS *****
tick=4 read=0 full=0 notEmpty=1 halfFull=1 
**********************
Accepted: 06 (tick=5)
***** FIFO STATUS *****
tick=5 read=0 full=0 notEmpty=1 halfFull=1 
**********************
Accepted: 07 (tick=6)
***** FIFO STATUS *****
tick=6 read=0 full=0 notEmpty=1 halfFull=1 
**********************
Accepted: 08 (tick=7)
***** FIFO STATUS *****
tick=7 read=0 full=0 notEmpty=1 halfFull=1 
**********************
Rejected: 09 (tick=8)
***** FIFO STATUS *****
tick=8 read=0 full=1 notEmpty=1 halfFull=1 
**********************
Rejected: 09 (tick=9)
***** FIFO STATUS *****
tick=9 read=0 full=1 notEmpty=1 halfFull=1 
**********************
Accepted: 09 (tick=10)
Reading next byte at tick=10, data=01
***** FIFO STATUS *****
tick=10 read=1 full=1 notEmpty=1 halfFull=1 
**********************
Accepted: 0a (tick=11)
Reading next byte at tick=11, data=02
***** FIFO STATUS *****
tick=11 read=1 full=1 notEmpty=1 halfFull=1 
**********************
Accepted: 0b (tick=12)
Reading next byte at tick=12, data=03
***** FIFO STATUS *****
tick=12 read=1 full=1 notEmpty=1 halfFull=1 
**********************
Reading next byte at tick=13, data=04
***** FIFO STATUS *****
tick=13 read=1 full=1 notEmpty=1 halfFull=1 
**********************
***** FIFO STATUS *****
tick=14 read=0 full=0 notEmpty=1 halfFull=1 
**********************
***** FIFO STATUS *****
tick=15 read=0 full=0 notEmpty=1 halfFull=1 
**********************
***** FIFO STATUS *****
tick=16 read=0 full=0 notEmpty=1 halfFull=1 
**********************
                1702 Finish Application of Stimulus
fifo8_tb.v:125: $finish called at 170200 (1ps)

*/

