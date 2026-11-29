`default_nettype none
`timescale 1ns / 1ps

module systb();
    reg clk;
    reg rst_n;
    reg ena;
    reg [7:0] ui_in;
    reg [7:0] uio_in;
    wire [7:0] uo_out;
    wire [7:0] uio_out;
    wire [7:0] uio_oe;

    tt_um_Tessera8 uut (
        .ui_in  (ui_in),    // Dedicated inputs
        .uo_out (uo_out),   // Dedicated outputs
        .uio_in (uio_in),   // IOs: Input path
        .uio_out(uio_out),  // IOs: Output path
        .uio_oe (uio_oe),   // IOs: Enable path (active high: 0=input, 1=output)
        .ena    (ena),      // enable - goes high when design is selected
        .clk    (clk),      // clock
        .rst_n  (rst_n)     // not reset
    );

    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end
    localparam BITP = 8640;

    task send_byte;
        input [7:0] d;
        integer i;
        begin
            ui_in[0] = 1'b0;
            #BITP;
            for (i = 0 ; i<8 ; i = i+1) begin
                ui_in[0] = d[i];
                #BITP;
            end
            ui_in[0] = 1'b1;
            #BITP;
        end
    endtask

    reg [7:0] rxb;
    integer j;
    always begin
        @(negedge uo_out[0]);
        if (rst_n == 1'b1) begin
            #(BITP + BITP/2);
            for (j = 0; j < 8; j = j + 1) begin
                rxb[j] = uo_out[0];
                #BITP;
            end
            $write("%c", rxb);
            $fflush();
        end
    end

    integer i;

    initial begin
        $dumpfile("test/sim_build/system.vcd");
        $dumpvars(0, systb);
        for (i = 0 ; i<512 ; i = i+1) uut.sr.fpga_mem[i] = 8'h00;
        $readmemh("test/p.hex" , uut.sr.fpga_mem);

        ena = 1;
        ui_in = 8'b00000001;
        uio_in = 8'h3C;
        rst_n = 0;

        force uut.ul.lda = 1'b0;
        #100;
        rst_n = 1;

        $display("--- CPU Booting ---");
        wait (uo_out[1] == 1'b1);
        $display("\n--- CPU Halted ---");

        #100000;
        $finish;
    end
endmodule
`default_nettype wire
