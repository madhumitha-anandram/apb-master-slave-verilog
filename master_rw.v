module master_rw(
    input clk,
    input reset_n,
    input transfer,
    input [31:0] addr,
    input [31:0] data,
    input write,
    input pready,
    input sel,
    input [31:0] prdata,
    output reg pselx,
    output reg penable,
    output reg [31:0] paddr,
    output reg [31:0] pwdata,
    output reg pwrite,
    output reg [31:0] rdata_out
);

    parameter idle = 2'b00, setup = 2'b01, access = 2'b10;
    reg [1:0] curr_state, next_state;
    reg sel_lat;              // holds sel across SETUP?ACCESS

    // State register
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            curr_state <= idle;
        else
            curr_state <= next_state;
    end

    // Latch sel during SETUP to hold through ACCESS
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            sel_lat <= 1'b0;
        else if (curr_state == setup)
            sel_lat <= sel;
    end

    // Next-state logic
    always @(*) begin
        case (curr_state)
            idle:    next_state = transfer ? setup : idle;
            setup:   next_state = access;
            access:  next_state = pready ? (transfer ? setup : idle) : access;
            default: next_state = idle;
        endcase
    end

    // Capture prdata
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            rdata_out <= 32'd0;
        else if (curr_state == access && pready && !write)
            rdata_out <= prdata;
    end

    // Output logic
    always @(*) begin
        pselx   = 1'b0;
        penable = 1'b0;
        paddr   = 32'd0;
        pwdata  = 32'd0;
        pwrite  = 1'b0;
        case (curr_state)
            idle: begin
                pselx   = 1'b0;
                penable = 1'b0;
                paddr   = 32'd0;
                pwdata  = 32'd0;
                pwrite  = 1'b0;
            end
            setup: begin
                pselx   = sel;        
                penable = 1'b0;
                paddr   = addr;
                pwrite  = write;
                pwdata  = write ? data : 32'd0;
            end
            access: begin
                pselx   = sel_lat;    
                penable = 1'b1;
                paddr   = addr;
                pwrite  = write;
                pwdata  = write ? data : 32'd0;
            end
            default: begin
                pselx   = 1'b0;
                penable = 1'b0;
                paddr   = 32'd0;
                pwdata  = 32'd0;
                pwrite  = 1'b0;
            end
        endcase
    end

endmodule


