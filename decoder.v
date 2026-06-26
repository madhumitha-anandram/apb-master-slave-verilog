module decoder(
    input pselx,
    output reg psel_1,
    output reg psel_2
);
    always @(*) begin
        case(pselx)
            1'b0: begin psel_1 = 1'b1; psel_2 = 1'b0; end
            1'b1: begin psel_1 = 1'b0; psel_2 = 1'b1; end
            default: begin psel_1 = 1'b0; psel_2 = 1'b0; end
        endcase
    end
endmodule

