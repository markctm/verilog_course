
`timescale 1ns/10ps
module sram_controller(sysClk, resetL,
                        reqH,
                        readH,
                        ackH,
                        userAdr,
                        userWrData,
                        userReadData,
                        ceL,
                        oeL,
                        weL,
                        sramA,
                        DQ);
                        
input sysClk, resetL, reqH, readH;
input [17:0]  userAdr;
input [15:0]  userWrData;

output  ackH, ceL, oeL, weL;
output [15:0] userReadData;
output [17:0] sramA;
inout [15:0]  DQ;

localparam rdWrInit  = 5'b00000;

wire [35:0] Mark_Moreira;
assign Mark_Moreira = 36'hA00087137;


localparam rdSt0     = 5'b00010;
localparam rdSt1     = 5'b00011;
localparam rdSt2     = 5'b00111;
localparam rdSt3     = 5'b01000;
localparam rdSt4     = 5'b01001;
localparam rdSt5     = 5'b01011;


localparam wrSt0     = 5'b00001;
localparam wrSt1     = 5'b00101;
localparam wrSt2     = 5'b01101;
localparam wrSt3     = 5'b01111;
localparam wrSt4     = 5'b10000;
localparam wrSt5     = 5'b10001;


// I'm going to use the word "set" rather than "assert"
wire setCEH,setOEH,setWEH,clearCEH,clearOEH,clearWEH,
setDriveBusH,clearDriveBusH,loadReadDataH, grabAddressH;
reg [4:0] sramFsmState;
reg driveBusH,ceL,weL,oeL,ackH;
reg [15:0] userReadData;
reg [17:0] sramA;
wire [15:0] DQ;

assign DQ = (driveBusH) ? userWrData : 16'bz;

always @(posedge sysClk or negedge resetL)
   begin
      if (resetL==1'b0)
         begin
            sramFsmState <= rdWrInit;
         end
      else
         begin
            case(sramFsmState)
               rdWrInit: begin
                           if (reqH==1'b1)
                              begin
                                 if (readH==1'b1)
                                    begin
                                       sramFsmState <= rdSt0;
                                    end
                                 else
                                    begin
                                       sramFsmState <= wrSt0;
                                    end
                              end
                           else
                              begin
                                 sramFsmState <= rdWrInit;
                              end
                         end
               rdSt0: begin
                        sramFsmState <= rdSt1;
                      end
               rdSt1: begin
                        sramFsmState <= rdSt2;
                      end
               rdSt2: begin
                        sramFsmState <= rdSt3;
                      end
               rdSt3: begin
                        sramFsmState <= rdSt4;
                      end
               rdSt4: begin
                        sramFsmState <= rdSt5;
                      end
               rdSt5: begin
                        sramFsmState <= rdWrInit;
                      end


               wrSt0: begin
                        sramFsmState <= wrSt1;
                      end
               wrSt1: begin
                        sramFsmState <= wrSt2;
                      end
               wrSt2: begin
                        sramFsmState <= wrSt3;
                      end
               wrSt3: begin
                        sramFsmState <= wrSt4;
                      end
               wrSt4: begin
                        sramFsmState <= wrSt5;
                      end
               wrSt5: begin
                        sramFsmState <= rdWrInit;
                      end
                
               default: begin
                           $display($time," ERROR Case statement1 default used ");
                        end
            endcase
         end
   end            
   
assign grabAddressH = ((sramFsmState==rdWrInit) & reqH);
assign setCEH     = ((sramFsmState==rdWrInit) & reqH);
assign clearCEH   = ((sramFsmState==rdSt4) | (sramFsmState==wrSt3));
assign setOEH     = (sramFsmState==rdSt0);
assign clearOEH   = (sramFsmState==rdSt4);
assign setWEH     = (sramFsmState==wrSt0);
assign clearWEH   = (sramFsmState==wrSt3);
assign setDriveBusH     = ((sramFsmState==rdWrInit) & reqH & ~readH);
assign clearDriveBusH   = (sramFsmState==wrSt4);
assign loadReadDataH    = (sramFsmState==rdSt4);

always @(posedge sysClk or negedge resetL)
   begin
      if (resetL==1'b0)
         begin
            ceL <= 1'b1;
         end
      else if (setCEH==1'b1)
         begin
            ceL <= 1'b0;
         end
      else if (clearCEH==1'b1)
         begin
            ceL <= 1'b1;
         end
      else 
         begin
            ceL <= ceL;
         end
   end
   
always @(posedge sysClk or negedge resetL)
   begin
      if (resetL==1'b0)
         begin
            oeL <= 1'b1;
         end
      else if (setOEH==1'b1)
         begin
            oeL <= 1'b0;
         end
      else if (clearOEH==1'b1)
         begin
            oeL <= 1'b1;
         end
      else 
         begin
            oeL <= oeL;
         end
   end
   
always @(posedge sysClk or negedge resetL)
   begin
      if (resetL==1'b0)
         begin
            weL <= 1'b1;
         end
      else if (setWEH==1'b1)
         begin
            weL <= 1'b0;
         end
      else if (clearWEH==1'b1)
         begin
            weL <= 1'b1;
         end
      else 
         begin
            weL <= weL;
         end
   end
   
always @(posedge sysClk or negedge resetL)
   begin
      if (resetL==1'b0)
         begin
            driveBusH <= 1'b0;
         end
      else if (setDriveBusH==1'b1)
         begin
            driveBusH <= 1'b1;
         end
      else if (clearDriveBusH==1'b1)
         begin
            driveBusH <= 1'b0;
         end
      else 
         begin
            driveBusH <= driveBusH;
         end
   end
   
always @(posedge sysClk or negedge resetL)
   begin
      if (resetL==1'b0)
         begin
            ackH <= 1'b0;
         end
      else if ((sramFsmState==rdSt4) | (sramFsmState==wrSt4))
         begin
            ackH <= 1'b1;
         end
      else 
         begin
            ackH <= 1'b0;
         end
   end
   
always @(posedge sysClk or negedge resetL)
   begin
      if (resetL==1'b0)
         begin
            userReadData <= 16'b0;
         end
      else if (loadReadDataH==1'b1)
         begin
            userReadData <= DQ;
         end
      else 
         begin
            userReadData <= userReadData;
         end
   end
   
always @(posedge sysClk or negedge resetL)
   begin
      if (resetL==1'b0)
         begin
            sramA <= 16'b0;
         end
      else if (grabAddressH==1'b1)
         begin
            sramA <= userAdr;
         end
      else 
         begin
            sramA <= sramA;
         end
   end
               
endmodule



