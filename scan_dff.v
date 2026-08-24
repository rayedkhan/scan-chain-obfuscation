`timescale 1ns/1ps

// A D flip-flop with a mux in front of it. scan_en picks between the
// functional input and the test input, which is the one change that lets every
// flop in a design be strung together into a shift register for test.
module scan_dff (
    input  wire clk,
    input  wire rst_n,
    input  wire d,
    input  wire scan_in,
    input  wire scan_en,
    output reg  q
);

    wire mux_out = scan_en ? scan_in : d;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            q <= 1'b0;
        else
            q <= mux_out;
    end

endmodule
