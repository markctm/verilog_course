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
