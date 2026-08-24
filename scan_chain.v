`timescale 1ns/1ps

// Seven scan flip-flops in series. A bit enters at scan_in, moves one flop per
// clock while scan_en is high, and leaves at scan_out seven clocks later.
// The functional inputs are tied to 0, so the test path is the whole design.
module scan_chain (
    input  wire clk,
    input  wire rst_n,
    input  wire scan_in,
    input  wire scan_en,
    output wire scan_out
);

    wire [6:0] q;

    // Each flop is fed by its neighbour; the first is fed from the pin.
    wire [6:0] chain_in = {q[5:0], scan_in};

    genvar i;
    generate
        for (i = 0; i < 7; i = i + 1) begin : chain
            scan_dff dff (
                .clk(clk),
                .rst_n(rst_n),
                .d(1'b0),
                .scan_in(chain_in[i]),
                .scan_en(scan_en),
                .q(q[i])
            );
        end
    endgenerate

    assign scan_out = q[6];

endmodule
