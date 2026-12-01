// Behavioral single-port synchronous RAM/ROM models for Verilator simulation,
// matching Intel Cyclone V altsyncram (UNREGISTERED output, NEW_DATA_NO_NBE_READ).

module s_mem (
    input  logic [7:0] address,
    input  logic       clock,
    input  logic [7:0] data,
    input  logic       wren,
    output logic [7:0] q
);
    logic [7:0] mem [0:255];
    initial begin
        for (int i = 0; i < 256; i++) mem[i] = 8'h00;
        q = 8'h00;
    end
    always_ff @(posedge clock) begin
        if (wren) begin
            mem[address] <= data;
            q <= data;
        end else begin
            q <= mem[address];
        end
    end
endmodule

module s_mem_2 (
    input  logic [7:0] address,
    input  logic       clock,
    input  logic [7:0] data,
    input  logic       wren,
    output logic [7:0] q
);
    logic [7:0] mem [0:255];
    initial begin
        for (int i = 0; i < 256; i++) mem[i] = 8'h00;
        q = 8'h00;
    end
    always_ff @(posedge clock) begin
        if (wren) begin
            mem[address] <= data;
            q <= data;
        end else begin
            q <= mem[address];
        end
    end
endmodule

module pt_mem (
    input  logic [7:0] address,
    input  logic       clock,
    input  logic [7:0] data,
    input  logic       wren,
    output logic [7:0] q
);
    logic [7:0] mem [0:255];
    initial begin
        for (int i = 0; i < 256; i++) mem[i] = 8'h00;
        q = 8'h00;
    end
    always_ff @(posedge clock) begin
        if (wren) begin
            mem[address] <= data;
            q <= data;
        end else begin
            q <= mem[address];
        end
    end
endmodule

module pt_mem_2 (
    input  logic [7:0] address,
    input  logic       clock,
    input  logic [7:0] data,
    input  logic       wren,
    output logic [7:0] q
);
    logic [7:0] mem [0:255];
    initial begin
        for (int i = 0; i < 256; i++) mem[i] = 8'h00;
        q = 8'h00;
    end
    always_ff @(posedge clock) begin
        if (wren) begin
            mem[address] <= data;
            q <= data;
        end else begin
            q <= mem[address];
        end
    end
endmodule

module copy_mem (
    input  logic [7:0] address,
    input  logic       clock,
    input  logic [7:0] data,
    input  logic       wren,
    output logic [7:0] q
);
    logic [7:0] mem [0:255];
    initial begin
        for (int i = 0; i < 256; i++) mem[i] = 8'h00;
        q = 8'h00;
    end
    always_ff @(posedge clock) begin
        if (wren) begin
            mem[address] <= data;
            q <= data;
        end else begin
            q <= mem[address];
        end
    end
endmodule

module ct_mem (
    input  logic [7:0] address,
    input  logic       clock,
    output logic [7:0] q
);
    logic [7:0] mem [0:255];
    string ct_file;

    initial begin
        for (int i = 0; i < 256; i++) mem[i] = 8'h00;
        q = 8'h00;
        if (!$value$plusargs("CT_FILE=%s", ct_file)) begin
            ct_file = "sim/tests/test2.memh";
        end
        $readmemh(ct_file, mem);
    end

    always_ff @(posedge clock) begin
        q <= mem[address];
    end
endmodule
