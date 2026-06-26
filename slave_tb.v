module slave_tb();

    reg clk, reset_n;
    reg pselx, penable, pwrite;
    reg [31:0] paddr, pwdata;
    wire [31:0] prdata;
    wire pready;

    // instantiate slave
    slave dut(
        .clk(clk),
        .reset_n(reset_n),
        .pselx(pselx),
        .penable(penable),
        .pwrite(pwrite),
        .paddr(paddr),
        .pwdata(pwdata),
        .prdata(prdata),
        .pready(pready)
    );

    always #5 clk = ~clk;

    // task for write transaction
    task apb_write(input [31:0] addr, input [31:0] data);
        begin
            // SETUP phase
            @(posedge clk); #1;
            pselx   = 1;
            penable = 0;
            pwrite  = 1;
            paddr   = addr;
            pwdata  = data;

            // ACCESS phase
            @(posedge clk); #1;
            penable = 1;

            // wait for pready
            @(posedge clk); #1;
            pselx   = 0;
            penable = 0;
            pwrite  = 0;

            $display("WRITE: addr=%h data=%h", addr, data);
        end
    endtask

    // task for read transaction
    task apb_read(input [31:0] addr);
        begin
            // SETUP phase
            @(posedge clk); #1;
            pselx   = 1;
            penable = 0;
            pwrite  = 0;
            paddr   = addr;

            // ACCESS phase
            @(posedge clk); #1;
            penable = 1;

            // wait for pready
            @(posedge clk); #1;
            pselx   = 0;
            penable = 0;

            $display("READ:  addr=%h data=%h", addr, prdata);
        end
    endtask

    initial begin
        // initialise
        clk     = 0;
        reset_n = 0;
        pselx   = 0;
        penable = 0;
        pwrite  = 0;
        paddr   = 0;
        pwdata  = 0;

        // apply reset
        #20;
        reset_n = 1;
        #10;

        // ?? TEST 1: single write then read back ??
        $display("--- TEST 1: Write then Read ---");
        apb_write(32'h00000010, 32'hdeadbeef);
        apb_read (32'h00000010);

        // check
        if(prdata === 32'hdeadbeef)
            $display("TEST 1 PASS: got %h", prdata);
        else
            $display("TEST 1 FAIL: got %h, expected deadbeef", prdata);

        #20;

        // ?? TEST 2: multiple writes, read back each ??
        $display("--- TEST 2: Multiple Writes ---");
        apb_write(32'h00000020, 32'hfacecafe);
        apb_write(32'h00000030, 32'habcd1234);
        apb_write(32'h00000040, 32'h12345678);

        apb_read(32'h00000020);
        if(prdata === 32'hfacecafe)
            $display("TEST 2a PASS: got %h", prdata);
        else
            $display("TEST 2a FAIL: got %h, expected facecafe", prdata);

        apb_read(32'h00000030);
        if(prdata === 32'habcd1234)
            $display("TEST 2b PASS: got %h", prdata);
        else
            $display("TEST 2b FAIL: got %h, expected abcd1234", prdata);

        apb_read(32'h00000040);
        if(prdata === 32'h12345678)
            $display("TEST 2c PASS: got %h", prdata);
        else
            $display("TEST 2c FAIL: got %h, expected 12345678", prdata);

        #20;

        // ?? TEST 3: reset during operation ??
        $display("--- TEST 3: Reset ---");
        apb_write(32'h00000050, 32'hcafebabe);
        reset_n = 0;
        #20;
        reset_n = 1;
        #10;
        // pready should be 0 after reset
        if(pready === 1'b0)
            $display("TEST 3 PASS: pready=0 after reset");
        else
            $display("TEST 3 FAIL: pready=%b after reset", pready);

        #50;
        $display("--- ALL TESTS DONE ---");
        $finish;
    end

endmodule
