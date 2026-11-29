`default_nettype none
module gpio (
    input clk, input rstn,
    input we, input [3:0] addr, input [7:0] wd, output reg [7:0] rd,
    input [7:0] inp, output reg [7:0] otp,
    input [7:0] uio_in, output reg [7:0] uio_oe, output reg [7:0] uio_out
);
    reg [15:0] cyc;

    always @(posedge clk) begin
        if (~rstn) begin
            cyc <= 16'd0;
            otp <= 8'b0;
            uio_oe <= 8'b0;
            uio_out <= 8'b0;
        end
        else begin
            cyc <= cyc + 16'd1;
            if (we) begin
                if (addr == 4'h2) otp <= wd;
                else if (addr == 4'h6) uio_out <= wd;
                else if (addr == 4'h7) uio_oe <= wd;
            end
        end
    end
    always @(*) begin
        case (addr)
            4'h2 : rd = otp;
            4'h3 : rd = inp;
            4'h4 : rd = cyc[7:0];
            4'h5 : rd = cyc[15:8];
            4'h6 : rd = uio_out;
            4'h7 : rd = uio_oe;
            4'h8 : rd = uio_in;
            default : rd = 8'b0;
        endcase
    end
endmodule
`default_nettype wire
