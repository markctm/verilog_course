`timescale 1ns/10ps

module sram_controller_tb();

reg tb_reqH, tb_readH, tb_sysClk, tb_resetL;
wire tb_ackH, tb_ceL, tb_oeL, tb_weL;
reg  [17:0] tb_userAdr;
reg  [15:0] tb_userWrData;
wire [15:0] tb_userReadData;
wire [17:0] tb_sramA;
wire [15:0] tb_DQ;

sram_controller sram_controller_inst0 (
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

GS74117AX gs74117ax_inst (
                        .ceL(tb_ceL),
                        .oeL(tb_oeL),
                        .weL(tb_weL),
                        .sramA(tb_sramA),
                        .DQ(tb_DQ)
);

integer i;
integer addr_1 = 18'h01379;
integer addr_2 = 18'h02468;
integer addr_3 = 18'h005a1;
initial begin

    $dumpfile("memory_waves.vcd");
    $dumpvars(0, sram_controller_tb);

    $dumpvars(0, gs74117ax_inst.myMemoryA[addr_1]); // Replace with your module/array path and depth
    $dumpvars(0, gs74117ax_inst.myMemoryA[addr_2]); // Replace with your module/array path and depth
    $dumpvars(0, gs74117ax_inst.myMemoryA[addr_3]); // Replace with your module/array path and depth
end

initial begin
   tb_sysClk = 1'b1;
  forever #1.5 tb_sysClk = ~tb_sysClk;
end



integer TB_STATES;
integer tick_count;
integer phase2_operation;
integer read_failures;
reg END_OF_TEST;
reg [15:0] expected_data;


localparam PHASE_WRITE = 1;
localparam PHASE_WRITE_END = 2;
localparam PHASE_READ = 3;
localparam PHASE_READ_END = 4;
localparam PHASE_WAIT = 5;
localparam PHASE_IDLE_1 = 6;
localparam PHASE_IDLE_2 = 7;
localparam PHASE2_START = 8;
localparam PHASE2_WAIT_ACK = 9;
localparam PHASE2_WAIT_END = 10;





initial begin

    // --------Initial conditions-----------

    TB_STATES = PHASE_WRITE;
    phase2_operation = 0;
    read_failures = 0;
    END_OF_TEST = 1'b0;


    tb_resetL = 1'b0;
    tb_reqH = 1'b0;
    tb_readH = 1'b0;
    tb_userAdr = 18'h01379;
    tb_userWrData = 16'h5A78;
    #1
    tb_resetL = 1'b1;
    tb_reqH = 1'b1;
    $display("Entering PHASE 1"); 

    for (tick_count = 1; tick_count <= 120 && !END_OF_TEST; tick_count = tick_count + 1)
    begin

        @(posedge tb_sysClk);
        #0.01;
        
        case (TB_STATES)
            
            //******************************* PHASE 1 *********************************
        
            PHASE_WRITE: begin

                
                tb_reqH = 1'b1;
                tb_userAdr = 18'h01379;
                tb_userWrData = 16'h5A78;

                if (tb_ackH) begin
                    tb_reqH = 1'b0;
                    TB_STATES = PHASE_READ;
                    $display("Phase 1 WRITE address=0x%05h data=0x%04h", tb_userAdr, tb_userWrData);
                end

            end

            PHASE_READ: begin

                tb_reqH = 1'b1;
                tb_readH = 1'b1;
                tb_userAdr = 18'h01379;


                if (tb_ackH) begin
                    TB_STATES = PHASE_IDLE_2;
                    tb_reqH = 1'b0;
                    tb_readH = 1'b0;
                    if (tb_userReadData === 16'h5A78)
                        $display("Phase 1 READ address=0x%05h data=0x%04h expected=0x5A78 PASS", tb_userAdr, tb_userReadData);
                    else begin
                        $display("Phase 1 READ address=0x%05h data=0x%04h expected=0x5A78 FAIL", tb_userAdr, tb_userReadData);
                        read_failures = read_failures + 1;
                    end
                    
                end

            end


            PHASE_IDLE_2: begin
                tb_reqH = 1'b0;
                tb_readH = 1'b0;
                TB_STATES = PHASE2_START;
            end

            //******************************* PHASE 2 *********************************

            PHASE2_START: begin
                tb_reqH = 1'b1;
                tb_readH = (phase2_operation >= 2);
                case (phase2_operation)
                    
                    //Write 
                    0: begin tb_userAdr = 18'h02468; tb_userWrData = 16'hA5C3; end
                    1: begin tb_userAdr = 18'h005A1; tb_userWrData = 16'h3C9F; end
                    
                    //READ
                    2: begin tb_userAdr = 18'h02468; expected_data = 16'hA5C3; end
                    3: begin tb_userAdr = 18'h005A1; expected_data = 16'h3C9F; end
                    4: begin tb_userAdr = 18'h01379; expected_data = 16'h5A78; end
                endcase
                TB_STATES = PHASE2_WAIT_ACK;
            end

            PHASE2_WAIT_ACK: begin
                if (tb_ackH) begin
                    if (!tb_readH)
                        $display("Phase 2 WRITE address=0x%05h data=0x%04h", tb_userAdr, tb_userWrData);
                    else if (tb_userReadData === expected_data)
                        $display("Phase 2 READ address=0x%05h data=0x%04h expected=0x%04h PASS", tb_userAdr, tb_userReadData, expected_data);
                    else begin
                        $display("Phase 2 READ address=0x%05h data=0x%04h expected=0x%04h FAIL", tb_userAdr, tb_userReadData, expected_data);
                        read_failures = read_failures + 1;
                    end
                    tb_reqH = 1'b0;
                    TB_STATES = PHASE2_WAIT_END;
                end
            end

            PHASE2_WAIT_END: begin
                if (!tb_ackH) begin
                    if (phase2_operation == 4)
                        END_OF_TEST = 1'b1;
                    else begin
                        phase2_operation = phase2_operation + 1;
                        TB_STATES = PHASE2_START;
                    end
                end
            end

        endcase
    end 



if (!END_OF_TEST)
    $fatal(1, "FAIL: testbench timed out before Phase 2 completed");
if (read_failures != 0)
    $fatal(1, "FAIL: %0d read check(s) failed", read_failures);
$display($time, "Finish Application of Stimulus");
$finish;
end




endmodule