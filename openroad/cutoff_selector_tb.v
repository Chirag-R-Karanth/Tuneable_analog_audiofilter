`timescale 1ns/1ps

module cutoff_selector_tb;
    reg clk = 0;
    reg reset = 1;
    reg [1:0] mode = 0;
    wire [2:0] select_en;
    integer from_mode;
    integer to_mode;

    cutoff_selector dut (.clk(clk), .reset(reset), .mode(mode), .select_en(select_en));
    always #5 clk = ~clk;

    function [2:0] decode(input [1:0] value);
        decode = (value == 3) ? 3'b000 : (3'b001 << value);
    endfunction

    task tick(input rst, input [1:0] next_mode, input [2:0] expected);
        begin
            @(negedge clk);
            reset = rst;
            mode = next_mode;
            @(posedge clk);
            #1;
            if (select_en !== expected)
                $fatal(1, "reset=%b mode=%b expected=%b actual=%b",
                       rst, next_mode, expected, select_en);
        end
    endtask

    initial begin
        for (from_mode = 0; from_mode < 4; from_mode = from_mode + 1) begin
            for (to_mode = 0; to_mode < 4; to_mode = to_mode + 1) begin
                tick(1, from_mode[1:0], 3'b000);
                tick(0, from_mode[1:0], decode(from_mode[1:0]));
                tick(0, to_mode[1:0], (from_mode == to_mode || from_mode == 3)
                    ? decode(to_mode[1:0]) : 3'b000);
                tick(0, to_mode[1:0], decode(to_mode[1:0]));
            end
        end
        tick(0, 2'b00, 3'b001);
        tick(0, 2'b01, 3'b000);
        tick(0, 2'b10, 3'b100);
        tick(1, 2'b10, 3'b000);
        $display("PASS: all mode transitions, back-to-back requests, and reset");
        $finish;
    end
endmodule
