module GS74117AX (
input ceL, oeL, weL,
input [17:0] sramA,
inout [15:0] DQ
)


wire [15:0] DQ;
reg [15:0] myMemoryA [0:262143]; 


assign DQ = (!ceL && !oeL && weL) ? myMemoryA[sramA] : 16'bz;

always @(*) begin
    if (!ceL && !weL)
        myMemoryA[sramA] <= DQ;
end

endmodule