`timescale 1ns/1ps

// Shifts the same pattern through the locked chain once per key combination.
// Every run starts from the same reset state, so the only variable is the key.
module tb_scan_chain_locked;

    localparam [6:0] PATTERN = 7'b1010100;

    reg  clk = 0;
    reg  rst_n;
    reg  scan_in;
    reg  scan_en;
    reg  key0;
    reg  key1;
    wire scan_out;

    reg [6:0] flush;
    reg [6:0] captured;
    integer   i;
    integer   k;

    scan_chain_locked dut (
        .clk(clk),
        .rst_n(rst_n),
        .scan_in(scan_in),
        .scan_en(scan_en),
        .key0(key0),
        .key1(key1),
        .scan_out(scan_out)
    );

    always #5 clk = ~clk;

    task shift_pattern;
        input [6:0] pattern;
        begin
            scan_en = 1;
            for (i = 0; i < 7; i = i + 1) begin
                flush[6-i] = scan_out;
                scan_in    = pattern[6-i];
                #10;
            end
            for (i = 0; i < 7; i = i + 1) begin
                captured[6-i] = scan_out;
                #10;
            end
        end
    endtask

    initial begin
        $dumpfile("scan_chain_locked.vcd");
        $dumpvars(0, tb_scan_chain_locked);

        $display("");
        $display("scan-in %b", PATTERN);
        $display("");
        $display("key0 key1   flush     scan-out");

        for (k = 0; k < 4; k = k + 1) begin
            rst_n   = 0;
            scan_en = 0;
            scan_in = 0;
            key0    = k[1];
            key1    = k[0];
            #10 rst_n = 1;

            shift_pattern(PATTERN);

            // Both verdicts are the same length: Verilog pads the shorter
            // string in a ternary out to the width of the longer one.
            $display("   %b    %b   %b   %b   %s", key0, key1, flush, captured,
                     (captured === PATTERN) ? "recovered" : "scrambled");
        end

        $display("");
        $finish;
    end

endmodule
