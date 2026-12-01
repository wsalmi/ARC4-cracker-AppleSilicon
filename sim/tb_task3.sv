`timescale 1ps / 1ps

module tb_task3;
    logic        clk   = 1'b0;
    logic        rst_n = 1'b1;
    logic        en    = 1'b0;
    logic        rdy;
    logic [23:0] key   = 24'h000018;

    logic [7:0]  ct_addr, ct_rddata;
    logic [7:0]  pt_addr, pt_rddata, pt_wrdata;
    logic        pt_wren;

    ct_mem ct (.address(ct_addr), .clock(clk), .q(ct_rddata));
    pt_mem pt (.address(pt_addr), .clock(clk), .data(pt_wrdata), .wren(pt_wren), .q(pt_rddata));

    arc4 dut (
        .clk(clk),
        .rst_n(rst_n),
        .en(en),
        .rdy(rdy),
        .key(key),
        .ct_addr(ct_addr),
        .ct_rddata(ct_rddata),
        .pt_addr(pt_addr),
        .pt_rddata(pt_rddata),
        .pt_wrdata(pt_wrdata),
        .pt_wren(pt_wren)
    );

    always #5 clk = ~clk;

    string vcd_file;
    int cycles;
    int msg_len;
    int non_ascii;
    string plaintext;

    initial begin
        if ($value$plusargs("VCD=%s", vcd_file)) begin
            $dumpfile(vcd_file);
            $dumpvars(0, tb_task3);
        end
        void'($value$plusargs("KEY=%h", key));

        repeat (2) @(posedge clk);
        rst_n = 1'b0;
        repeat (5) @(posedge clk);
        rst_n = 1'b1;

        cycles = 0;
        while (!rdy && cycles < 1000) begin
            @(posedge clk);
            cycles++;
        end
        if (!rdy) begin
            $display("FAIL [task3]: arc4 never became ready after reset");
            $fatal(1);
        end

        en = 1'b1;
        @(posedge clk);
        en = 1'b0;

        cycles = 0;
        @(posedge clk);
        while (!rdy && cycles < 50000) begin
            @(posedge clk);
            cycles++;
        end
        @(posedge clk);

        if (!rdy) begin
            $display("FAIL [task3]: arc4 timed out decrypting key=0x%06X", key);
            $fatal(1);
        end

        msg_len = ct.mem[0];
        non_ascii = 0;
        plaintext = "";
        for (int i = 0; i < msg_len; i++) begin
            logic [7:0] ch;
            ch = pt.mem[i];
            if (ch < 8'h20 || ch > 8'h7E) begin
                non_ascii++;
                plaintext = {plaintext, "."};
            end else begin
                plaintext = {plaintext, string'(ch)};
            end
        end

        if (msg_len == 0 || non_ascii > 0) begin
            $display("FAIL [task3]: key=0x%06X len=%0d non_ascii=%0d text=\"%s\"", key, msg_len, non_ascii, plaintext);
            $fatal(1);
        end

        $display("PASS [task3]: key=0x%06X len=%0d cycles=%0d text=\"%s\"", key, msg_len, cycles, plaintext);
        $finish;
    end
endmodule
