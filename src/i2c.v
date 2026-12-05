`default_nettype none
module i2c (
    input clk, input rstn,
    input we, input [3:0] addr, input [7:0] wd, output reg [7:0] rd,
    input sda_in, output reg sda_out, output reg scl_out, output reg i2c_en
);
    localparam [2:0] IDL = 3'd0, GO = 3'd1, DAT = 3'd2, ACK = 3'd3, STOP = 3'd4;
    reg [2:0] s, bcnt;
    reg [1:0] ph;
    reg [7:0] div, scnt, shreg;
    reg bz, ack_er, ack_s, is_rx;

    always @(posedge clk) begin
        if (~rstn) begin
            s <= IDL;
            bcnt <= 3'd0;
            ph <= 2'd0;
            div <= 8'd0;
            scnt <= 8'd0;
            shreg <= 8'd0;
            bz <= 1'b0;
            ack_er <= 1'b0;
            ack_s <= 1'b0;
            is_rx <= 1'b0;
            i2c_en <= 1'b0;
            sda_out <= 1'b1;
            scl_out <= 1'b1;
        end
        else begin
            if (s == IDL) begin
                scnt <= 8'd0;
                ph <= 2'd0;
            end
            else begin
                if (scnt >= div) begin
                    case (s)
                        GO : begin
                            case (ph)
                                2'd0 : sda_out <= 1'b1;
                                2'd1 : scl_out <= 1'b1;
                                2'd2 : begin
                                    sda_out <= 1'b0;
                                    scl_out <= 1'b1;
                                end
                                2'd3 : begin
                                    scl_out <= 1'b0;
                                    bz <= 1'b0;
                                    s <= IDL;
                                end
                            endcase
                        end
                        DAT : begin
                            case (ph)
                                2'd0 : sda_out <= is_rx ? 1'b1 : shreg[7];
                                2'd1 : begin
                                    scl_out <= 1'b1;
                                end
                                2'd2 : begin
                                    scl_out <= 1'b1;
                                    shreg <= {shreg[6:0], sda_in};
                                end
                                2'd3 : begin
                                    scl_out <= 1'b0;
                                    if (bcnt == 3'd0) s <= ACK;
                                    else bcnt <= bcnt - 3'd1;
                                end
                            endcase
                        end
                        ACK : begin
                            case (ph)
                                2'd0 : sda_out <= is_rx ? ack_s : 1'b1;
                                2'd1 : begin
                                    scl_out <= 1'b1;
                                end
                                2'd2 : begin
                                    scl_out <= 1'b1;
                                    ack_er <= is_rx ? ack_er : sda_in;
                                end
                                2'd3 : begin
                                    scl_out <= 1'b0;
                                    bz <= 1'b0;
                                    s <= IDL;
                                end
                            endcase
                        end
                        STOP : begin
                            case (ph)
                                2'd0 : begin
                                    sda_out <= 1'b0;
                                    scl_out <= 1'b0;
                                end
                                2'd1 : begin
                                    sda_out <= 1'b0;
                                    scl_out <= 1'b1;
                                end
                                2'd2 : begin
                                    sda_out <= 1'b1;
                                    scl_out <= 1'b1;
                                end
                                2'd3 : begin
                                    sda_out <= 1'b1;
                                    scl_out <= 1'b1;
                                    bz <= 1'b0;
                                    s <= IDL;
                                end
                            endcase
                        end
                        default : s <= IDL;
                    endcase

                    scnt <= 8'd0;
                    ph <= ph + 2'd1;
                end
                else scnt <= scnt + 8'd1;
            end

            if (we) begin
                case (addr)
                    4'h0 : begin
                        shreg <= wd;
                        is_rx <= 1'b0;
                        ack_er <= 1'b0;
                        bz <= 1'b1;
                        bcnt <= 3'd7;
                        ph <= 2'd0;
                        scnt <= 8'd0;
                        s <= DAT;
                    end
                    4'h1 : begin
                        i2c_en <= wd[0];
                        ack_s <= wd[4];
                        if (wd[1]) begin
                            bz <= 1'b1;
                            ph <= 2'd0;
                            scnt <= 8'd0;
                            s <= GO;
                        end
                        else if (wd[2]) begin
                            bz <= 1'b1;
                            ph <= 2'd0;
                            scnt <= 8'd0;
                            s <= STOP;
                        end
                        else if (wd[3]) begin
                            is_rx <= 1'b1;
                            bz <= 1'b1;
                            bcnt <= 3'd7;
                            ph <= 2'd0;
                            scnt <= 8'd0;
                            s <= DAT;
                        end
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
            4'h1 : rd = {5'b0, ack_er, bz, i2c_en};
            4'h2 : rd = div;
            default : rd = 8'b0;
        endcase
    end
endmodule
`default_nettype wire

