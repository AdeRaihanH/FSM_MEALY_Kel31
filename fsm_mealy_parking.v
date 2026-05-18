module fsm_mealy_parking(
    input clk,
    input rst,
    input w,
    output reg y,
    output reg [1:0] state
);

    reg [1:0] next_state;

    // STATE REGISTER
    always @(posedge clk or posedge rst) begin
        if (rst)
            state <= 2'b00;
        else
            state <= next_state;
    end

    // NEXT STATE
    always @(*) begin
        case (state)
            2'b00: next_state = (w) ? 2'b01 : 2'b00;
            2'b01: next_state = 2'b10;
            2'b10: next_state = (w) ? 2'b10 : 2'b11;
            2'b11: next_state = (w) ? 2'b01 : 2'b00;
            default: next_state = 2'b00;
        endcase
    end

    // OUTPUT MEALY
    always @(*) begin
        y = (state[0] & w) | (state[1] & ~state[0]);
    end

endmodule
