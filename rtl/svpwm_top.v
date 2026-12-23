`timescale 1ns / 1ps

// Top-level 3-phase SVPWM controller
module svpwm_top #(
    parameter WIDTH = 12,
    parameter DT_WIDTH = 8,
    parameter CARRIER_MAX = 1000
)(
    input  wire                clk,
    input  wire                rst_n,
    input  signed [WIDTH-1:0]  va_in,
    input  signed [WIDTH-1:0]  vb_in,
    input  signed [WIDTH-1:0]  vc_in,
    input  wire [DT_WIDTH-1:0] deadtime_clks,
    input  wire                fault_trip,
    output wire [2:0]          pwm_h,
    output wire [2:0]          pwm_l,
    output wire [WIDTH-1:0]    duty_a_out,
    output wire [WIDTH-1:0]    duty_b_out,
    output wire [WIDTH-1:0]    duty_c_out
);
    reg [WIDTH-1:0] carrier;
    reg             counting_down;

    // Triangle wave carrier (0 -> CARRIER_MAX -> 0)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            carrier <= 0;
            counting_down <= 1'b0;
        end else if (!counting_down) begin
            if (carrier >= CARRIER_MAX - 1) counting_down <= 1'b1;
            carrier <= carrier + 1'b1;
        end else begin
            if (carrier <= 1) counting_down <= 1'b0;
            carrier <= carrier - 1'b1;
        end
    end

    svpwm_duty_gen #(
        .WIDTH(WIDTH),
        .HALF_CARRIER(CARRIER_MAX / 2)
    ) duty_calc (
        .va_in(va_in), .vb_in(vb_in), .vc_in(vc_in),
        .duty_a(duty_a_out), .duty_b(duty_b_out), .duty_c(duty_c_out)
    );

    // Phase A, B, C dead-time drivers
    pwm_deadtime_trip #(.WIDTH(WIDTH), .DT_WIDTH(DT_WIDTH)) leg_a (
        .clk(clk), .rst_n(rst_n), .duty(duty_a_out), .carrier(carrier),
        .deadtime_clks(deadtime_clks), .fault_trip(fault_trip),
        .pwm_h(pwm_h[0]), .pwm_l(pwm_l[0])
    );

    pwm_deadtime_trip #(.WIDTH(WIDTH), .DT_WIDTH(DT_WIDTH)) leg_b (
        .clk(clk), .rst_n(rst_n), .duty(duty_b_out), .carrier(carrier),
        .deadtime_clks(deadtime_clks), .fault_trip(fault_trip),
        .pwm_h(pwm_h[1]), .pwm_l(pwm_l[1])
    );

    pwm_deadtime_trip #(.WIDTH(WIDTH), .DT_WIDTH(DT_WIDTH)) leg_c (
        .clk(clk), .rst_n(rst_n), .duty(duty_c_out), .carrier(carrier),
        .deadtime_clks(deadtime_clks), .fault_trip(fault_trip),
        .pwm_h(pwm_h[2]), .pwm_l(pwm_l[2])
    );
endmodule
