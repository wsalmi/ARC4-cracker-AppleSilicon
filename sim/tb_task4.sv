`timescale 1ps / 1ps

module tb_task4;
    logic       CLOCK_50 = 1'b0;
    logic [3:0] KEY      = 4'b1111;
    logic [9:0] SW       = 10'b0;
    logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
    logic [9:0] LEDR;

    task4 dut (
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
            $dumpvars(0, tb_task4);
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
            $display("FAIL [task4]: Timed out after %0d cycles (last key tried=0x%06X)", cycles, dut.key_output);
            $fatal(1);
        end

        msg_len = dut.ct.mem[0];
        plaintext = "";
        for (int i = 0; i < msg_len; i++) begin
            plaintext = {plaintext, string'(dut.crk.s.mem[i])};
        end

        if (!dut.key_valid) begin
            $display("FAIL [task4]: Exhausted search in %0d cycles without valid key", cycles);
            $fatal(1);
        end

        $display("PASS [task4]: key=0x%06X key_valid=%0b cycles=%0d len=%0d text=\"%s\"",
                 dut.key, dut.key_valid, cycles, msg_len, plaintext);
        $finish;
    end
endmodule
