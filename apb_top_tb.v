module apb_top_tb();
    reg clk, reset_n;
    reg transfer, write, sel;
    reg [31:0] addr, data;
    wire [31:0] rdata_out;

    apb_top dut(
        .clk(clk),
        .reset_n(reset_n),
        .transfer(transfer),
        .write(write),
        .sel(sel),
        .addr(addr),
        .data(data),
        .rdata_out(rdata_out)
    );

    always #5 clk = ~clk;

    // Write task
    task apb_write(
        input sel_in,
        input [31:0] wr_addr,
        input [31:0] wr_data
    );
        begin
            @(posedge clk); #1;
            transfer = 1;
            sel      = sel_in;
            addr     = wr_addr;
            data     = wr_data;
            write    = 1;

            @(posedge clk); #1;
            transfer = 0;

            @(posedge dut.pready);
            @(posedge clk); #1;

            $display("WRITE: slave=%0d addr=%h data=%h",
                     sel_in, wr_addr, wr_data);
        end
    endtask

    // Read task
    task apb_read(
        input sel_in,
        input [31:0] rd_addr,
        input [31:0] expected
    );
        begin
            @(posedge clk); #1;
            transfer = 1;
            sel      = sel_in;
            addr     = rd_addr;
            write    = 0;

            @(posedge clk); #1;
            transfer = 0;

            @(posedge dut.pready);
            @(posedge clk); #1;
            @(posedge clk); #1;

            $display("READ:  slave=%0d addr=%h got=%h expected=%h %s",
                sel_in, rd_addr, rdata_out, expected,
                (rdata_out === expected) ? "PASS" : "FAIL");
        end
    endtask

    initial begin
        clk      = 0;
        reset_n  = 0;
        transfer = 0;
        write    = 0;
        sel      = 0;
        addr     = 0;
        data     = 0;

        #20; reset_n = 1; #10;

        // ?? TEST 1: slave1 write and read back ??
        $display("--- TEST 1: Slave1 Write/Read ---");
        apb_write(1'b0, 32'h00000010, 32'hdeadbeef);
        apb_read (1'b0, 32'h00000010, 32'hdeadbeef);

        #20;

        // ?? TEST 2: slave2 write and read back ??
        $display("--- TEST 2: Slave2 Write/Read ---");
        apb_write(1'b1, 32'h00000020, 32'hfacecafe);
        apb_read (1'b1, 32'h00000020, 32'hfacecafe);

        #20;

        // ?? TEST 3: both slaves, multiple addresses ??
        $display("--- TEST 3: Both Slaves Multiple Addresses ---");
        apb_write(1'b0, 32'h00000030, 32'habcd1234);  // slave1
        apb_write(1'b1, 32'h00000030, 32'h12345678);  // slave2 same addr

        apb_read (1'b0, 32'h00000030, 32'habcd1234);  // slave1 ? should be independent
        apb_read (1'b1, 32'h00000030, 32'h12345678);  // slave2 ? should be independent

        #20;

        // ?? TEST 4: slave1 does not affect slave2 and vice versa ??
        $display("--- TEST 4: Slave Isolation ---");
        apb_write(1'b0, 32'h00000040, 32'haaaabbbb);  // write slave1
        apb_write(1'b1, 32'h00000040, 32'hccccdddd);  // write slave2

        apb_read (1'b0, 32'h00000040, 32'haaaabbbb);  // read slave1 ? must not see ccccdddd
        apb_read (1'b1, 32'h00000040, 32'hccccdddd);  // read slave2 ? must not see aaaabbbb

        #20;

        // ?? TEST 5: overwrite in each slave ??
        $display("--- TEST 5: Overwrite ---");
        apb_write(1'b0, 32'h00000010, 32'hcafebabe);  // overwrite slave1
        apb_read (1'b0, 32'h00000010, 32'hcafebabe);

        apb_write(1'b1, 32'h00000020, 32'hbeefcafe);  // overwrite slave2
        apb_read (1'b1, 32'h00000020, 32'hbeefcafe);

        #20;

        // ?? TEST 6: reset clears rdata_out ??
        $display("--- TEST 6: Reset ---");
        apb_write(1'b0, 32'h00000050, 32'h11223344);
        reset_n = 0; #20; reset_n = 1; #10;
        if(rdata_out === 32'd0)
            $display("TEST 6 PASS: rdata_out cleared after reset");
        else
            $display("TEST 6 FAIL: rdata_out=%h after reset", rdata_out);

        #50;
        $display("--- ALL TESTS COMPLETE ---");
        $finish;
    end
endmodule
