`timescale 1ps / 1ps

module tb_task1;
    logic       CLOCK_50 = 1'b0;
    logic [3:0] KEY      = 4'b1111;
    logic [9:0] SW       = 10'b0;
    logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
    logic [9:0] LEDR;

    task1 dut (
        .CLOCK_50(CLOCK_50),
        .KEY(KEY),
        .SW(SW),
        .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2),
        .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5),
        .LEDR(LEDR)
    );

    always #5 CLOCK_50 = ~CLOCK_50;

    string vcd_file;
    int cycles;
    int errors;

    initial begin
        if ($value$plusargs("VCD=%s", vcd_file)) begin
            $dumpfile(vcd_file);
            $dumpvars(0, tb_task1);
        end

        repeat (2) @(posedge CLOCK_50);
        KEY[3] = 1'b0;
        @(posedge CLOCK_50);
        KEY[3] = 1'b1;

        cycles = 0;
        while (dut.state != 4 && cycles < 5000) begin
            @(posedge CLOCK_50);
            cycles++;
        end
        @(posedge CLOCK_50);

        if (dut.state != 4 && cycles >= 5000) begin
            $display("FAIL [task1]: Timed out waiting for init completion (state=%0d)", dut.state);
            $fatal(1);
        end

        errors = 0;
        for (int i = 0; i < 256; i++) begin
            if (dut.s.mem[i] !== i[7:0]) begin
                if (errors < 10)
                    $display("  Mismatch at S[%0d]: got 0x%02x, expected 0x%02x", i, dut.s.mem[i], i[7:0]);
                errors++;
            end
        end

        if (errors == 0) begin
            $display("PASS [task1]: S[0..255] initialized in %0d cycles", cycles);
            $finish;
        end else begin
            $display("FAIL [task1]: %0d mismatches in S[0..255]", errors);
            $fatal(1);
        end
    end
endmodule
