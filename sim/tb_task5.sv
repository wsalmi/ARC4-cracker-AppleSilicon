`timescale 1ps / 1ps

module tb_task5;
    logic       CLOCK_50 = 1'b0;
    logic [3:0] KEY      = 4'b1111;
    logic [9:0] SW       = 10'b0;
    logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
    logic [9:0] LEDR;

    task5 dut (
        .CLOCK_50(CLOCK_50),
        .KEY(KEY),
        .SW(SW),
        .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2),
        .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5),
        .LEDR(LEDR)
    );

    always #5 CLOCK_50 = ~CLOCK_50;

    string vcd_file;
    longint max_cycles = 50000000;
    longint cycles;
    int msg_len;
    string plaintext;

    initial begin
        if ($value$plusargs("VCD=%s", vcd_file)) begin
            $dumpfile(vcd_file);
            $dumpvars(0, tb_task5);
        end
        void'($value$plusargs("MAX_CYCLES=%d", max_cycles));

        repeat (2) @(posedge CLOCK_50);
        KEY[3] = 1'b0;
        repeat (5) @(posedge CLOCK_50);
        KEY[3] = 1'b1;

        cycles = 0;
        while (dut.top_state != 4 && (max_cycles == 0 || cycles < max_cycles)) begin
            @(posedge CLOCK_50);
            cycles++;
        end

        if (dut.top_state != 4) begin
            $display("FAIL [task5]: Timed out after %0d cycles (top=%0d dc=%0d crk1_st=%0d k1=0x%06x r1=%0b kv1=%0b crk2_st=%0d k2=0x%06x r2=%0b kv2=%0b)",
                     cycles, dut.top_state, dut.dc.state, dut.dc.crk1.state, dut.dc.key_1, dut.dc.rdy_1, dut.dc.key_valid_1,
                     dut.dc.crk2.state, dut.dc.key_2, dut.dc.rdy_2, dut.dc.key_valid_2);
            $fatal(1);
        end

        if (!dut.key_valid) begin
            $display("FAIL [task5]: Exhausted search in %0d cycles without valid key", cycles);
            $fatal(1);
        end

        msg_len = dut.ct.mem[0];
        plaintext = "";
        if (dut.dc.key_valid_1) begin
            for (int i = 0; i < msg_len; i++) begin
                plaintext = {plaintext, string'(dut.dc.crk1.s.mem[i])};
            end
        end else begin
            for (int i = 0; i < msg_len; i++) begin
                plaintext = {plaintext, string'(dut.dc.crk2.s3.mem[i])};
            end
        end

        $display("PASS [task5]: key=0x%06X key_valid=%0b cycles=%0d len=%0d text=\"%s\"",
                 dut.key, dut.key_valid, cycles, msg_len, plaintext);
        $finish;
    end
endmodule
