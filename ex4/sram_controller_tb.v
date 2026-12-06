
`timescale 1ns/10ps

module sram_controller_tb();

reg tb_reqH, tb_readH, tb_sysClk;
wire tb_ackH, tb_ceL, tb_oeL, tb_weL;
reg [17:0] tb_userAdr;
reg [15:0] tb_userWrData;
wire [15:0] tb_userReadData;
wire [17:0] tb_sramA;
wire [15:0] tb_DQ;

sram_controller sram_controller_tb (
                        .sysClk(tb_sysClk),
                        .resetL(tb_resetL),
                        .reqH(tb_reqH),
                        .readH(tb_readH),
                        .ackH(tb_ackH),
                        .userAdr(tb_userAdr),
                        .userWrData(tb_userWrData),
                        .userReadData(tb_userReadData),
                        .ceL(tb_ceL),
                        .oeL(tb_oeL),
                        .weL(tb_weL),
                        .sramA(tb_sramA),
                        .DQ(tb_DQ)
);


reg tb_ceL, tb_oeL, tb_weL;

GS74117AX gs74117ax_inst (
                        .ceL(tb_ceL),
                        .oeL(tb_oeL),
                        .weL(tb_weL),
                        .sramA(tb_sramA),
                        .DQ(tb_DQ)
);


initial begin
   $dumpfile("memory_waves.vcd");
   $dumpvars(0, sram_controller_tb);
end

initial begin
   tb_sysClk = 1'b1;
  forever #1.5 tb_sysClk = ~tb_sysClk;
end


initial begin
   
    // --------Initial conditions-----------
    tb_resetL = 1'b0;


    for (tick_count = 1; tick_count <= 16; tick_count = tick_count + 1) 
    begin
        @(posedge tb_sysClk);
    end 























endmodule