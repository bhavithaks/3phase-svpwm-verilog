`timescale 1ns / 1ps

// Takes 3-phase signed inputs, applies min-max zero-sequence offset (SVPWM)
// so we get ~15% extra bus utilization, and shifts them into 0..1000 duty counts.
module svpwm_duty_gen #(
    parameter WIDTH = 12,
    parameter HALF_CARRIER = 500
)(
    input  signed [WIDTH-1:0] va_in,
    input  signed [WIDTH-1:0] vb_in,
    input  signed [WIDTH-1:0] vc_in,
    output reg    [WIDTH-1:0] duty_a,
    output reg    [WIDTH-1:0] duty_b,
    output reg    [WIDTH-1:0] duty_c
);
    reg signed [WIDTH-1:0] vmax, vmin, v_off;
    reg signed [WIDTH:0]   temp_a, temp_b, temp_c;

    always @(*) begin
        // Find max and min across the three phases
        vmax = va_in;
        if (vb_in > vmax) vmax = vb_in;
        if (vc_in > vmax) vmax = vc_in;

        vmin = va_in;
        if (vb_in < vmin) vmin = vb_in;
        if (vc_in < vmin) vmin = vc_in;

        // Shift right by 1 instead of /2 so synthesis just rewires bits
        v_off = (vmax + vmin) >>> 1;

        // Center around HALF_CARRIER so duty matches our 0..CARRIER_MAX counter
        temp_a = (va_in - v_off) + HALF_CARRIER;
        temp_b = (vb_in - v_off) + HALF_CARRIER;
        temp_c = (vc_in - v_off) + HALF_CARRIER;

        // Clamp to avoid wraparound if input over-modulates
        duty_a = (temp_a < 0) ? 0 : (temp_a > (2*HALF_CARRIER)) ? (2*HALF_CARRIER) : temp_a[WIDTH-1:0];
        duty_b = (temp_b < 0) ? 0 : (temp_b > (2*HALF_CARRIER)) ? (2*HALF_CARRIER) : temp_b[WIDTH-1:0];
        duty_c = (temp_c < 0) ? 0 : (temp_c > (2*HALF_CARRIER)) ? (2*HALF_CARRIER) : temp_c[WIDTH-1:0];
    end
endmodule
