`timescale 1ns/1ps

// scan_chain with two key bits XORed into the shift path.
//
// key0 sits on the wire feeding flop 3 and key1 on the wire feeding flop 5, so
// a bit travelling the full chain is inverted once for each key bit that is 1.
// The flops and the timing are untouched. The whole lock is two key pins and
// two gates, which is the reason a defence like this is affordable at all.
module scan_chain_locked (
    input  wire clk,
    input  wire rst_n,
    input  wire scan_in,
    input  wire scan_en,
    input  wire key0,
    input  wire key1,
    output wire scan_out
);

    wire [6:0] q;

    // Zero everywhere except the two tapped positions.
    wire [6:0] key_mask = {1'b0, key1, 1'b0, key0, 3'b000};

    // The lock. Without the mask this is exactly scan_chain.
    wire [6:0] chain_in = {q[5:0], scan_in} ^ key_mask;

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
