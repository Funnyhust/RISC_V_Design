`timescale 1ns / 1ps

module tb_regfile;

    reg         clk;
    reg         rst;
    reg         we;
    reg  [4:0]  addr_a;
    reg  [4:0]  addr_b;
    reg  [4:0]  addr_d;
    reg  [31:0] data_d;
    wire [31:0] data_a;
    wire [31:0] data_b;

    regfile dut (
        .clk    (clk),
        .rst    (rst),
        .we     (we),
        .addr_a (addr_a),
        .addr_b (addr_b),
        .addr_d (addr_d),
        .data_d (data_d),
        .data_a (data_a),
        .data_b (data_b)
    );

    // clock 10ns
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $display("=== START TB REGFILE ===");

        rst    = 1'b1;
        we     = 1'b0;
        addr_a = 5'd0;
        addr_b = 5'd0;
        addr_d = 5'd0;
        data_d = 32'd0;

        #12;
        rst = 1'b0;

        // Test 1: ghi x5 = 123
        @(negedge clk);
        we     = 1'b1;
        addr_d = 5'd5;
        data_d = 32'd123;

        @(posedge clk);
        #1;
        addr_a = 5'd5;
        addr_b = 5'd0;
        #1;
        $display("Test1: x5 = %d (expect 123)", data_a);

        // Test 2: ghi x10 = 0xA5A5A5A5, đọc lại
        @(negedge clk);
        addr_d = 5'd10;
        data_d = 32'hA5A5A5A5;

        @(posedge clk);
        #1;
        addr_a = 5'd10;
        #1;
        $display("Test2: x10 = 0x%h (expect A5A5A5A5)", data_a);

        // Test 3: thử ghi x0, phải luôn = 0
        @(negedge clk);
        addr_d = 5'd0;
        data_d = 32'hFFFFFFFF;

        @(posedge clk);
        #1;
        addr_a = 5'd0;
        #1;
        $display("Test3: x0 = 0x%h (expect 00000000)", data_a);

        // Test 4: đọc đồng thời 2 cổng
        @(negedge clk);
        we     = 1'b0;
        addr_a = 5'd5;
        addr_b = 5'd10;
        #1;
        $display("Test4: x5 = %d, x10 = 0x%h (expect 123, A5A5A5A5)", data_a, data_b);

        // Test 5: bypass cùng chu kỳ
        @(negedge clk);
        we     = 1'b1;
        addr_d = 5'd7;
        data_d = 32'd777;
        addr_a = 5'd7;
        addr_b = 5'd7;
        #1;
        $display("Test5-before-clock (bypass): data_a = %d, data_b = %d (expect 777, 777)", data_a, data_b);

        @(posedge clk);
        #1;
        $display("Test5-after-clock: x7 = %d (expect 777)", data_a);

        $display("=== END TB REGFILE ===");
        #10;
        $finish;
    end

endmodule