`timescale 1ns / 1ps

module tb_dmem;

    reg         clk;
    reg         mem_rw;
    reg  [2:0]  func3;
    reg  [31:0] addr;
    reg  [31:0] din;
    wire [31:0] dout;

    // Khởi tạo khối DMEM
    dmem dut (
        .clk    (clk),
        .mem_rw (mem_rw),
        .func3  (func3),
        .addr   (addr),
        .din    (din),
        .dout   (dout)
    );

    // Khai báo lại các constant để dễ test
    localparam FUNC3_B  = 3'b000;
    localparam FUNC3_H  = 3'b001;
    localparam FUNC3_W  = 3'b010;
    localparam FUNC3_BU = 3'b100;
    localparam FUNC3_HU = 3'b101;

    // Clock 10ns
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $display("=== START TB DMEM ===");

        // Khởi tạo
        mem_rw = 1'b0;
        func3  = FUNC3_W;
        addr   = 32'd0;
        din    = 32'd0;

        // ============================================
        // Test 1: SW (Store Word) rồi LW (Load Word)
        // ============================================
        @(negedge clk);
        mem_rw = 1'b1;
        func3  = FUNC3_W;
        addr   = 32'd0;
        din    = 32'hDEADBEEF;

        @(posedge clk); #1;
        mem_rw = 1'b0;
        #1;
        $display("Test1 LW : addr=0x%h -> 0x%h (Expect: DEADBEEF)", addr, dout);

        // ============================================
        // Test 2: SW tại địa chỉ khác
        // ============================================
        @(negedge clk);
        mem_rw = 1'b1;
        addr   = 32'd100;
        din    = 32'h12345678;

        @(posedge clk); #1;
        mem_rw = 1'b0;
        #1;
        $display("Test2 LW : addr=0x%h -> 0x%h (Expect: 12345678)", addr, dout);

        // ============================================
        // Test 3: LB (Load Byte) - đọc từng byte, kiểm tra Little-Endian
        // Địa chỉ 100: byte 0x78 (LSB), 101: 0x56, 102: 0x34, 103: 0x12
        // ============================================
        mem_rw = 1'b0;
        func3  = FUNC3_BU;

        addr = 32'd100; #10;
        $display("Test3 LBU: addr=%0d -> 0x%h (Expect: 00000078)", addr, dout);

        addr = 32'd101; #10;
        $display("Test3 LBU: addr=%0d -> 0x%h (Expect: 00000056)", addr, dout);

        addr = 32'd102; #10;
        $display("Test3 LBU: addr=%0d -> 0x%h (Expect: 00000034)", addr, dout);

        addr = 32'd103; #10;
        $display("Test3 LBU: addr=%0d -> 0x%h (Expect: 00000012)", addr, dout);

        // ============================================
        // Test 4: SB (Store Byte) - ghi 1 byte vào giữa word
        // ============================================
        @(negedge clk);
        mem_rw = 1'b1;
        func3  = FUNC3_B;
        addr   = 32'd101;        // Ghi đè byte thứ 2 của word tại 100
        din    = 32'h000000AA;   // Chỉ lấy din[7:0] = 0xAA

        @(posedge clk); #1;
        mem_rw = 1'b0;
        func3  = FUNC3_W;
        addr   = 32'd100;
        #1;
        $display("Test4 LW : addr=%0d -> 0x%h (Expect: 1234AA78, byte 101 = AA)", addr, dout);

        // ============================================
        // Test 5: LB (Load Byte có dấu) vs LBU (không dấu)
        // Byte 0xAA = 10101010, bit dấu = 1 -> LB phải sign-extend
        // ============================================
        func3 = FUNC3_B;
        addr  = 32'd101; #10;
        $display("Test5 LB : addr=%0d -> 0x%h (Expect: FFFFFFAA, sign-extended)", addr, dout);

        func3 = FUNC3_BU;
        addr  = 32'd101; #10;
        $display("Test5 LBU: addr=%0d -> 0x%h (Expect: 000000AA, zero-extended)", addr, dout);

        // ============================================
        // Test 6: SH (Store Halfword) + LH / LHU
        // ============================================
        @(negedge clk);
        mem_rw = 1'b1;
        func3  = FUNC3_H;
        addr   = 32'd200;
        din    = 32'h0000F0F0;   // Ghi halfword 0xF0F0

        @(posedge clk); #1;
        mem_rw = 1'b0;

        func3 = FUNC3_H;
        addr  = 32'd200; #10;
        $display("Test6 LH : addr=%0d -> 0x%h (Expect: FFFFF0F0, sign-extended)", addr, dout);

        func3 = FUNC3_HU;
        addr  = 32'd200; #10;
        $display("Test6 LHU: addr=%0d -> 0x%h (Expect: 0000F0F0, zero-extended)", addr, dout);

        $display("=== END TB DMEM ===");
        #10;
        $finish;
    end
endmodule
