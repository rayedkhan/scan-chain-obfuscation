`timescale 1ns/1ps

// Shifts one pattern through the unlocked chain and prints what comes back.
module tb_scan_chain;

    localparam [6:0] PATTERN = 7'b1010100;

    reg  clk = 0;
    reg  rst_n;
    reg  scan_in;
    reg  scan_en;
    wire scan_out;

    reg [6:0] flush;     // reset state leaving the chain while the pattern goes in
    reg [6:0] captured;  // the pattern itself, seven clocks later
    integer   i;

    scan_chain dut (
        .clk(clk),
        .rst_n(rst_n),
        .scan_in(scan_in),
        .scan_en(scan_en),
        .scan_out(scan_out)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("scan_chain.vcd");
        $dumpvars(0, tb_scan_chain);

        rst_n   = 0;
        scan_en = 0;
        scan_in = 0;
        #10 rst_n = 1;

        scan_en = 1;

        // Shifting the pattern in pushes the reset state out ahead of it.
        for (i = 0; i < 7; i = i + 1) begin
            flush[6-i] = scan_out;
            scan_in    = PATTERN[6-i];
            #10;
        end

        for (i = 0; i < 7; i = i + 1) begin
            captured[6-i] = scan_out;
            #10;
        end

        $display("");
        $display("scan-in   %b", PATTERN);
        $display("flush     %b", flush);
        // Both verdicts are the same length: Verilog pads the shorter string
        // in a ternary out to the width of the longer one.
        $display("scan-out  %b   %s", captured,
                 (captured === PATTERN) ? "recovered" : "scrambled");
        $display("");
        $finish;
    end

endmodule
