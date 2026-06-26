module slave(
    input clk,
    input reset_n,
    input pselx,
    input penable,
    input pwrite,
    input [31:0] paddr,
    input [31:0] pwdata,
    output reg [31:0] prdata,   // ? now reg, not wire
    output reg pready
);
    reg [31:0] mem [1023:0];
    reg [31:0] addr_lat;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            pready   <= 1'b0;
            addr_lat <= 32'd0;
            prdata   <= 32'd0;
        end
        else begin
            pready <= 1'b0;

            if (pselx && !penable) begin
                // SETUP ? latch address
                addr_lat <= paddr;
            end

            else if (pselx && penable) begin
                // ACCESS
                pready <= 1'b1;
                if (pwrite)
                    mem[addr_lat] <= pwdata;
                else
                    prdata <= mem[addr_lat]; // ? registered read output
            end
        end
    end
endmodule
