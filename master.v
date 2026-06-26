module master(
input clk,
input reset_n,
input transfer,
input [31:0] addr,
input [31:0] wdata,
input write,
input pready,
output reg pselx,
output reg penable,
output reg [31:0] paddr,
output reg [31:0] pwdata,
output reg pwrite
);

parameter idle = 2'b00, setup = 2'b01, access = 2'b10;

reg [1:0] curr_state, next_state;

always@(posedge clk or negedge reset_n) begin
if(reset_n==0)
curr_state<=idle;
else
curr_state<=next_state;
end

always@(*) begin
case (curr_state)
idle: begin
if(transfer)
next_state = setup;
else 
next_state = idle;
end

setup: begin

next_state =  access;
end

access: begin
if(pready) begin
if(transfer)
next_state = setup;
else
next_state = idle;
end
else
next_state = access;
end

default : next_state = idle;
endcase
end

always @(*) begin
    pselx = 0; penable = 0;   // safe defaults
    paddr = 0; pwdata = 0; pwrite = 0;
    case (curr_state)
        idle:   begin pselx=0; penable=0; paddr=0; pwdata=0; pwrite=0; end
        setup:  begin pselx=1; penable=0; paddr=addr; pwdata=wdata; pwrite=write; end
        access: begin pselx=1; penable=1; paddr=addr; pwdata=wdata; pwrite=write; end
        default: begin pselx=0; penable=0; paddr=0; pwdata=0; pwrite=0; end
    endcase
end

endmodule


 

