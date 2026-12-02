`default_nettype none
module spi (
    input clk, input rstn,
    input we, input [3:0] addr, input [7:0] wd, output reg [7:0] rd,
    input miso, output reg sck, output reg mosi, output reg csn,  output reg spi_en
);
    reg [2:0] bcnt;
    reg [7:0] div, scnt, shreg;
    reg s, miso_lat, hf, bz;


    always @(posedge clk) begin
        if (~rstn) begin
            csn <= 1'b1;
            spi_en <= 1'b0;
            sck <= 1'b0;
            mosi <= 1'b0;
            bcnt <= 3'd0;
            div <= 8'd0;
            scnt <= 8'd0;
            shreg <= 8'd0;
            s <= 1'b0;
            hf <= 1'b0;
            bz <= 1'b0;
            miso_lat <= 1'b0;
        end
        else begin
            case (s)
                1'b0 : begin
                    scnt <= 8'd0;
                    hf <= 1'b0;
                    sck <= 1'b0;
                end
                1'b1 : begin
                    if (scnt >= div) begin
                        scnt <= 8'd0;
                        if (hf) begin
                            sck <= 1'b0;
                            shreg <= {shreg[6:0] , miso_lat};
                            mosi <= shreg[6];
                            if (bcnt == 3'd0) begin
                                bz <= 1'b0;
                                s <= 1'b0;
                            end
                            else begin
                                bcnt <= bcnt - 3'd1;
                                hf <= 1'b0;
                            end
                        end
                        else begin
                            sck <= 1'b1;
                            miso_lat <= miso;
                            hf <= 1'b1;
                        end
                    end
                    else scnt <= scnt + 8'd1;
                end
                default : ;
            endcase
            if (we) begin
                case (addr)
                    4'h0 : begin
                        shreg <= wd;
                        mosi <= wd[7];
                        bcnt <= 3'd7;
                        hf <= 1'b0;
                        scnt <= 8'd0;
                        bz <= 1'b1;
                        s <= 1'b1;
                    end
                    4'h1 : begin
                        spi_en <= wd[0];
                        csn <= wd[1];
                    end
                    4'h2 : begin
                        div <= wd;
                        scnt <= 8'd0;
                    end
                    default : ;
                endcase
            end
        end
    end

    always @(*) begin
        case (addr)
            4'h0 : rd = shreg;
            4'h1 : rd = {5'b0, csn, bz, spi_en};
            4'h2 : rd = div;
            default : rd = 8'b0;
        endcase
    end
    
endmodule
`default_nettype wire
