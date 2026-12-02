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
end


integer tick_count;
integer tx_idx;

initial begin
   
    // --------Initial conditions-----------
    tb_resetL = 1'b0;
    tb_rxByteAvailH = 1'b0;
    tb_getNextByteH = 1'b0;
    tb_rxByte = 8'h00;
    tx_idx = 0;
    tb_rxByte = test_bytes[0];

    // reset
    #5
    tb_resetL = 1'b1;
    #50
    tb_rxByteAvailH = 1'b1;


    for (tick_count = 1; tick_count <= 16; tick_count = tick_count + 1) begin
        
        $display("****(tick=%0d)****", tick_count);
        #1
        if (tb_rxByteAvailH) begin
            if (tb_rxAckH) begin
                $display("rxByte Write Accepted: %h ", tb_rxByte);
                tx_idx = tx_idx + 1;
            end else begin
                $display("rxByte Write Rejected: %h ", tb_rxByte );
            end
        end
           
            
        if (tb_getNextByteH) begin
            $display("Reading next byte at data=%h",  tb_rxData);
        end
        $display("FIFO STATUS : tick=%0d read=%b full=%b notEmpty=%b halfFull=%b",
                tick_count,
                tb_getNextByteH,
                tb_fifoFullH,
                tb_fifoNotEmptyH,
                tb_fifoGTHalfFullH,
                );

        @(posedge tb_sysClk);
        #1

        tb_rxByteAvailH = (tick_count < 13);
        tb_getNextByteH = ((tick_count > 9) && (tick_count < 14) && tb_fifoNotEmptyH); 
        #1
        tb_rxByte = test_bytes[tx_idx]; 
        $display("****END (tick=%0d)****", tick_count);
        $display("");
    end

    $display($time, "Finish Application of Stimulus");
    $finish;
end



endmodule