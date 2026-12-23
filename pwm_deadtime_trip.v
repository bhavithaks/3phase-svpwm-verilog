`timescale 1ns / 1ps

// Half-bridge gate driver logic with configurable dead-time and emergency trip.
// Whenever a switch turns on, the opposite one drops low immediately and we wait
// deadtime_clks before enabling the new side.
module pwm_deadtime_trip #(
    parameter WIDTH = 12,
    parameter DT_WIDTH = 8
)(
    input  wire                clk,
    input  wire                rst_n,
    input  wire [WIDTH-1:0]    duty,
    input  wire [WIDTH-1:0]    carrier,
    input  wire [DT_WIDTH-1:0] deadtime_clks,
    input  wire                fault_trip,
    output reg                 pwm_h,
    output reg                 pwm_l
);
    wire raw_pwm = (duty > carrier);

    reg [DT_WIDTH-1:0] cnt_h;
    reg [DT_WIDTH-1:0] cnt_l;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pwm_h <= 1'b0;
            pwm_l <= 1'b0;
            cnt_h <= 0;
            cnt_l <= 0;
        end else if (fault_trip) begin
            // Kill both switches on the next clock edge during a fault
            pwm_h <= 1'b0;
            pwm_l <= 1'b0;
            cnt_h <= 0;
            cnt_l <= 0;
        end else if (raw_pwm) begin
            pwm_l <= 1'b0;
            cnt_l <= 0;
            if (cnt_h < deadtime_clks) begin
                pwm_h <= 1'b0;
                cnt_h <= cnt_h + 1'b1;
            end else begin
                pwm_h <= 1'b1;
            end
        end else begin
            pwm_h <= 1'b0;
            cnt_h <= 0;
            if (cnt_l < deadtime_clks) begin
                pwm_l <= 1'b0;
                cnt_l <= cnt_l + 1'b1;
            end else begin
                pwm_l <= 1'b1;
            end
        end
    end
endmodule
