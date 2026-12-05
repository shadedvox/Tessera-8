`default_nettype none
module rom (input [8:0] addr , output reg [7:0] dat);
    always @(*) begin
        case (addr)
            9'h00 : dat = 8'h67; // EXEC INS
            9'h01 : dat = 8'h01; // HLT INS 
            default : dat = 8'h01;
        endcase
    end
endmodule
`default_nettype wire
