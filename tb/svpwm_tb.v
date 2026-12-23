`timescale 1ns / 1ps

module svpwm_tb;
    reg clk = 0;
    reg rst_n = 0;
    reg signed [11:0] va_in = 0, vb_in = 0, vc_in = 0;
    reg [7:0] deadtime_clks = 8'd15; // 150 ns dead-time @ 100 MHz
    reg fault_trip = 0;

    wire [2:0]  pwm_h, pwm_l;
    wire [11:0] duty_a_out, duty_b_out, duty_c_out;

    integer i;
    integer err_cnt = 0;
    real angle;
    real pi = 3.14159265359;

    svpwm_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .va_in(va_in),
        .vb_in(vb_in),
        .vc_in(vc_in),
        .deadtime_clks(deadtime_clks),
        .fault_trip(fault_trip),
        .pwm_h(pwm_h),
        .pwm_l(pwm_l),
        .duty_a_out(duty_a_out),
        .duty_b_out(duty_b_out),
        .duty_c_out(duty_c_out)
    );

    always #5 clk = ~clk; // 100 MHz

    // Catch any high/low overlap immediately
    always @(posedge clk) begin
        if ((pwm_h & pwm_l) !== 3'b000) begin
            $display("Shoot-through at t=%0t! H=%b L=%b", $time, pwm_h, pwm_l);
            err_cnt = err_cnt + 1;
        end
    end

    initial begin
        $dumpfile("svpwm.vcd");
        $dumpvars(1, svpwm_tb); // level 1 keeps the VCD small enough for EPWave

        #20 rst_n = 1;

        // 360 steps for one electrical cycle; amp=550 intentionally tests >500 headroom
        for (i = 0; i < 360; i = i + 1) begin
            angle = (i * 2.0 * pi) / 360.0;
            va_in = $rtoi(550.0 * $sin(angle));
            vb_in = $rtoi(550.0 * $sin(angle - 2.0*pi/3.0));
            vc_in = $rtoi(550.0 * $sin(angle + 2.0*pi/3.0));

            // Quick fault test near the end of the cycle
            if (i == 300) fault_trip = 1'b1;
            if (i == 315) fault_trip = 1'b0;

            #10;
        end

        $display("Done. Shoot-through errors: %0d", err_cnt);
        $finish;
    end
endmodule
