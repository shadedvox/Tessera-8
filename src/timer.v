`default_nettype none
module timer (
    input clk, input rstn,
    input we, input [3:0] addr, input [7:0] wd, output reg [7:0] rd,
    output wire pwmo , output reg pwme);

    reg [15:0] cnt, top, cmp;
    reg [7:0] pres, scnt;
    reg t_en, ovf;
    reg pwm_q;

    always @(posedge clk) begin
        if (~rstn) begin
            cnt <= 16'd0;
            top <= 16'hFFFF;
            cmp <= 16'h0000;
            pres <= 8'b0;
            scnt <= 8'b0;
            t_en <= 1'b0;
            pwme <= 1'b0;
            ovf <= 1'b0;
            pwm_q <= 1'b0;
        end
        else begin
            pwm_q <= pwme && (cnt < cmp);

            if (t_en) begin
                if (scnt == pres) begin
                    scnt <= 8'd0;
                    if (cnt == top) begin
                        cnt <= 16'd0;
                        ovf <= 1'b1;
                    end
                    else cnt <= cnt + 16'd1;
                end
                else scnt <= scnt + 8'd1;
            end
            if (we) begin
                case (addr)
                    4'h0 , 4'h1 : begin
                        cnt <= 16'd0;
                        scnt <= 8'd0;
                    end
                    4'h2 : begin
                        top[7:0] <= wd;
                        cnt <= 16'd0;
                    end
                    4'h3 : begin
                        top[15:8] <= wd;
                        cnt <= 16'd0;
                    end
                    4'h4 : cmp[7:0] <= wd;
                    4'h5 : cmp[15:8] <= wd;
                    4'h6 : begin
                        t_en <= wd[0];
                        pwme <= wd[1];
                        if (wd[7]) ovf <= 1'b0;
                    end
                    4'h7 : begin
                        pres <= wd;
                        scnt <= 8'd0;
                    end
                    default : ;
                endcase
            end
        end
    end

    always @(*) begin
        case (addr)
            4'h0 : rd = cnt[7:0];
            4'h1 : rd = cnt[15:8];
            4'h2 : rd = top[7:0];
            4'h3 : rd = top[15:8];
            4'h4 : rd = cmp[7:0];
            4'h5 : rd = cmp[15:8];
            4'h6 : rd = {ovf, 5'b0, pwme, t_en};
            4'h7 : rd = pres;
            default : rd = 8'b0;
        endcase
    end

    assign pwmo = pwm_q;

endmodule
`default_nettype wire
