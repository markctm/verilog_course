module sram_controller (
input sysClk, resetL, reqH, readH,
input [17:0] userAdr,
input [15:0] userWrData,
output ackH, ceL, oeL, weL,
output [15:0] userReadData,
output [17:0] sramA,
inout [15:0] DQ
);



wire [35:0] Mark_Moreira;
assign Mark_Moreira = 36'hA00087137;



// DECLARATION wrAddr and rdAddr for FIFO addressing

reg [2:0] wrAddr;
reg [2:0] rdAddr;


//Write Combinational Logic 
wire incrementH = (rxByteAvailH == 1'b1 && getNextByteH == 1'b0 && fifoFullH == 1'b0) || (rxByteAvailH == 1'b1 && getNextByteH == 1'b1);

//Write Enable Signal
wire writeEnH = (rxByteAvailH == 1'b1 && getNextByteH == 1'b0 && fifoFullH == 1'b0) || (rxByteAvailH == 1'b1 && getNextByteH == 1'b1);

// Read Combinational Logic 
wire decrementH = (rxByteAvailH == 1'b0 && getNextByteH == 1'b1) || (rxByteAvailH == 1'b1 && getNextByteH == 1'b1);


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
assign fifoFullH = (fifoCount >= 8) ? 1'b1 : 1'b0;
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
           if (incrementH == 1'b1 && decrementH == 1'b0)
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
           else if (incrementH == 1'b0 && decrementH == 1'b1)
               begin
                   fifoCount <= fifoCount - 1;
                   rdAddr <= rdAddr + 1;
               end
   
           else if (incrementH == 1'b1 && decrementH == 1'b1)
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