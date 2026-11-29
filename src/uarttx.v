`default_nettype none
module uarttx ( input clk , input rstn , input txt , input txs , input [7:0] txd , output reg tx , output wire txr);
    localparam IDL = 3'd0, SYNC = 3'd1, GO = 3'd2 , DAT = 3'd3 , STOP = 3'd4; 
    reg [2:0] s;
    reg [7:0] sr;
    reg [2:0] c;

    always @(posedge clk) begin
        if (~rstn) begin
            s <= IDL;
            sr <= 8'b0;
            c <= 3'd0;
            tx <= 1'b1;
        end
        else begin
            case (s)
                IDL : begin
                    tx <= 1'b1;
                    if (txs) begin
                        sr <= txd;
                        c <= 3'd0;
                        s <= SYNC;
                    end
                    else s <= IDL;
                end
                SYNC : begin
                    tx <= 1'b1;
                    if (txt) s <= GO;
                    else s <= SYNC;
                end
                GO : begin
                    tx <= 1'b0;
                    if (txt) s <= DAT;
                    else s <= GO;
                end
                DAT : begin
                    tx <= sr[0];
                    if (txt) begin
                        sr <= {1'b0 , sr[7:1]};
                        if (c == 3'd7) s <= STOP;
                        else begin
                            s <= DAT;
                            c <= c + 3'd1;
                        end
                    end
                    else s <= DAT;
                end
                STOP : begin
                    tx <= 1'b1;
                    if (txt) s <= IDL;
                    else s <= STOP;
                end
                default : ;
            endcase
        end
    end
    assign txr = (s == IDL);
endmodule
`default_nettype wire
