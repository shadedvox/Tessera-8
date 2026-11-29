`default_nettype none
module i2c (
    input clk, input rstn,
    input we, input [3:0] addr, input [7:0] wd, output reg [7:0] rd,
    input sda_in, output reg sda_out, output reg scl_out, output reg i2c_en);
    localparam [2:0] IDL = 3'b0, GO = 3'd1, DAT = 3'd2, ACK = 3'd3, STOP = 3'd4;
    reg [2:0] s, bcnt;
    reg [1:0] ph;
    reg [7:0] div, scnt, shreg;
    reg bz, ack_er, ack_s, is_rx;

    always @(posedge clk) begin
        
    end
    

endmodule
`default_nettype wire
