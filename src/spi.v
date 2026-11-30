`default_nettype none
module spi (
    input clk, input rstn,
    input we, input [3:0] addr, input [7:0] wd, output reg [7:0] rd,
    input miso, output reg sck, output reg mosi, output reg csn,  output reg spi_en
);
    reg [2:0] bcnt;
    reg [7:0] div, scnt, shreg;
    reg s, miso_lat, hf, bz;

    
endmodule
`default_nettype wire
