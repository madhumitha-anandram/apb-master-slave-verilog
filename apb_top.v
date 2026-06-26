module apb_top(
    input clk,
    input reset_n,
    input transfer,
    input write,
    input sel,
    input [31:0] addr,
    input [31:0] data,
    output [31:0] rdata_out
);
    wire pready, penable, pselx, pwrite;
    wire [31:0] prdata, paddr, pwdata;
    wire [31:0] prdata_1, prdata_2;
    wire psel_1, psel_2;
    wire pready_1, pready_2;

    decoder dec(pselx, psel_1, psel_2);

    multiplexer mux(
        prdata_1, prdata_2,
        pready_1, pready_2,
        pselx,
        prdata, pready
    );

    master_rw master_dut(
        clk, reset_n, transfer, addr, data,
        write, pready, sel, prdata,
        pselx, penable, paddr, pwdata, pwrite,
        rdata_out
    );

    slave slave1(clk, reset_n, psel_1, penable, pwrite, paddr, pwdata, prdata_1, pready_1);
    slave slave2(clk, reset_n, psel_2, penable, pwrite, paddr, pwdata, prdata_2, pready_2);

endmodule
