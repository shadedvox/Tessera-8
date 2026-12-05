/*
`default_nettype none
module sramw ( 
    input  wire       clk, 
    input  wire       ena, 
    input  wire       we, 
    input  wire [8:0] addr, 
    input  wire [7:0] wd, 
    output wire [7:0] rd
);

`ifdef SIM
    reg [7:0] fpga_mem [0:511];
    reg [7:0] fpga_q;
    
    always @(posedge clk) begin
        if (ena) begin
            if (we) fpga_mem[addr] <= wd;
            else    fpga_q <= fpga_mem[addr];
        end
    end
    
    assign rd = fpga_q;

`else
    gf180mcu_fd_ip_sram__sram512x8m8wm1 u_sram (
        .CLK  (clk),
        .CEN  (~ena),
        .GWEN (~we),
        .WEN  (8'h00),
        .A    (addr),
        .D    (wd),
        .Q    (rd)
    );
`endif

endmodule
`default_nettype wire
*/

`default_nettype none
module sramw ( 
    input  wire       clk, 
    input  wire       ena, 
    input  wire       we, 
    input  wire [8:0] addr, 
    input  wire [7:0] wd, 
    output wire [7:0] rd
);

`ifdef SIM
    reg [7:0] fpga_mem [0:511];
    reg [7:0] fpga_q;
    
    always @(posedge clk) begin
        if (ena) begin
            if (we) fpga_mem[addr] <= wd;
            else    fpga_q <= fpga_mem[addr];
        end
    end
    
    assign rd = fpga_q;

`else
    gf180mcu_fd_ip_sram__sram512x8m8wm1 u_sram0 (
        .CLK  (clk),
        .CEN  (~ena),
        .GWEN (~we),
        .WEN  (8'h00),
        .A    (addr),
        .D    (wd),
        .Q    (rd)
    );

    wire [7:0] rd1;

    (* keep *)
    gf180mcu_fd_ip_sram__sram512x8m8wm1 u_sram1 (
        .CLK  (clk),
        .CEN  (1'b1),
        .GWEN (1'b1),
        .WEN  (8'hFF),
        .A    (9'd0),
        .D    (8'd0),
        .Q    (rd1)
    );

    wire _unused = &{rd1, 1'b0};
`endif

endmodule
`default_nettype wire

