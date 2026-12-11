// Registered, active-high enables for the three paired resistor selections.
module cutoff_selector (
    input wire clk,
    input wire reset,
    input wire [1:0] mode,
    output reg [2:0] select_en
);
    wire [2:0] requested;

    assign requested[0] = (mode == 2'b00);
    assign requested[1] = (mode == 2'b01);
    assign requested[2] = (mode == 2'b10);

    always @(posedge clk) begin
        if (reset)
            select_en <= 3'b000;
        else if (select_en != requested)
            // Spend a full clock period with all switches open between modes.
            select_en <= (select_en == 3'b000) ? requested : 3'b000;
    end
endmodule
