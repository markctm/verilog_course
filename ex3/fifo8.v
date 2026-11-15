module fifo8 (
    input clk, resetL, rxByteAvailH, getNextByteH,
    input [7:0] rxByte,
    output reg rxAckH, fifoNotEmptyH, fifoFullH, fifoGTHalfFullH,
    output reg [7:0] rxData
);

reg [2:0] wrAddr;
reg [2:0] rdAddr;
reg [3:0] fifoCount;

reg [7:0] byte0;
reg [7:0] byte1;
reg [7:0] byte2;
reg [7:0] byte3;
reg [7:0] byte4;
reg [7:0] byte5;
reg [7:0] byte6;
reg [7:0] byte7;

reg pendingWrite;
reg [7:0] pendingData;
reg doRead;
reg doCommit;
reg acceptWrite;
reg [3:0] nextCount;
reg [2:0] nextWrAddr;
reg [2:0] nextRdAddr;

always @(posedge clk or negedge resetL)
begin
    if (resetL == 1'b0)
    begin
        fifoCount <= 4'd0;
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
        pendingWrite <= 1'b0;
        pendingData <= 8'd0;
        rxAckH <= 1'b0;
        
        fifoNotEmptyH <= 1'b0;
        fifoGTHalfFullH <= 1'b0;
        fifoFullH <= 1'b0;
    end
    else
    begin
        doCommit = (pendingWrite == 1'b1);
        doRead = (getNextByteH == 1'b1) && (fifoCount > 4'd0);
        nextCount = fifoCount;
        nextWrAddr = wrAddr;
        nextRdAddr = rdAddr;

        if (doCommit)
        begin
            case (wrAddr)
                3'b000: byte0 <= pendingData;
                3'b001: byte1 <= pendingData;
                3'b010: byte2 <= pendingData;
                3'b011: byte3 <= pendingData;
                3'b100: byte4 <= pendingData;
                3'b101: byte5 <= pendingData;
                3'b110: byte6 <= pendingData;
                3'b111: byte7 <= pendingData;
            endcase
            nextWrAddr = wrAddr + 3'b001;
            nextCount = nextCount + 4'd1;
        end

        if (doRead)
        begin
            nextRdAddr = rdAddr + 3'b001;
            nextCount = nextCount - 4'd1;
        end

        acceptWrite = (rxByteAvailH == 1'b1) && (nextCount < 4'd8);
        rxAckH <= acceptWrite;
        pendingWrite <= acceptWrite;
        if (acceptWrite)
        begin
            pendingData <= rxByte;
        end

        wrAddr <= nextWrAddr;
        rdAddr <= nextRdAddr;
        fifoCount <= nextCount;
        fifoNotEmptyH <= (nextCount > 4'd0) ? 1'b1 : 1'b0;
        fifoGTHalfFullH <= (nextCount >= 4'd4) ? 1'b1 : 1'b0;
        fifoFullH <= ((nextCount >= 4'd8) || ((nextCount == 4'd7) && (acceptWrite == 1'b1))) ? 1'b1 : 1'b0;
    end
end

always @(*)
begin
    case (rdAddr)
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
