module master_tb();
    reg clk, reset_n;
    wire pselx;
    wire penable;           
    wire [31:0] paddr;
    wire [31:0] pwdata;
    wire pwrite;
    reg pready;
    reg transfer;
    reg [31:0] addr;
    reg [31:0] wdata;
    reg write;

    master dut (
        clk,
        reset_n,
        transfer,
        addr,
        wdata,
        write,
        pready,
        pselx,
        penable,
        paddr,
        pwdata,
        pwrite
    );

    initial {clk, transfer, addr, wdata, write} = 0;
    always #5 clk = ~clk;

    initial begin
        reset_n = 0;
        write   = 1;
        pready  = 0;
        #20;
        reset_n = 1;

        @(posedge clk); #1;     
        transfer = 1;
        addr  = 32'habcd1234;
        wdata = 32'hfacecafe;
        write = 1;

        @(posedge clk); #1;
        transfer = 0;

        repeat(3) begin
            @(posedge clk); #1; pready = 1;  
            @(posedge clk); #1; pready = 0;
        end

        #50;
        $finish;
    end
endmodule
