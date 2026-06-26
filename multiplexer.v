module multiplexer(
    input [31:0] prdata_1,
    input [31:0] prdata_2,
    input pready_1,
    input pready_2,
    input pselx,            
    output reg [31:0] prdata,
    output reg pready
);
    always @(*) begin
        case(pselx)
            1'b0: begin prdata = prdata_1; pready = pready_1; end
            1'b1: begin prdata = prdata_2; pready = pready_2; end
            default: begin prdata = 32'd0; pready = 1'b0; end
        endcase
    end
endmodule
