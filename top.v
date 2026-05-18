module top(
    input CLK100MHZ,
    input BTNC,
    input [0:0] SW,
    output [6:0] SEG,
    output [3:0] AN
);

    // =========================
    // CLOCK DIVIDER (biar lambat)
    // =========================
    reg [25:0] counter = 0;
    reg slow_clk = 0;

    always @(posedge CLK100MHZ) begin
        counter <= counter + 1;
        if (counter == 50_000_000) begin
            counter <= 0;
            slow_clk <= ~slow_clk;
        end
    end

    // =========================
    // FSM
    // =========================
    wire y;
    wire [1:0] state;

    fsm_mealy_parking fsm (
        .clk(slow_clk),
        .rst(BTNC),
        .w(SW[0]),
        .y(y),
        .state(state)
    );

    // =========================
    // CONVERT STATE → DIGIT
    // =========================
    reg [3:0] digit;

    always @(*) begin
        case(state)
            2'b00: digit = 4'd0;
            2'b01: digit = 4'd1;
            2'b10: digit = 4'd2;
            2'b11: digit = 4'd3;
            default: digit = 4'd0;
        endcase
    end

    // =========================
    // SCANNING 4 DIGIT
    // =========================
    reg [1:0] scan = 0;

    always @(posedge CLK100MHZ) begin
        scan <= scan + 1;
    end

    reg [3:0] an_reg;

    always @(*) begin
        case(scan)
            2'b00: an_reg = 4'b1110;
            2'b01: an_reg = 4'b1101;
            2'b10: an_reg = 4'b1011;
            2'b11: an_reg = 4'b0111;
        endcase
    end

    // =========================
    // 7 SEGMENT
    // =========================
    wire [6:0] seg_wire;

    seven_segment sseg (
        .digit(digit),
        .seg(seg_wire)
    );

    assign SEG = seg_wire;
    assign AN  = an_reg;

endmodule
