`timescale 1ns / 1ps

module tb_imem;

    reg  [31:0] addr;
    wire [31:0] inst;

    // Khởi tạo khối IMEM
    imem dut (
        .addr (addr),
        .inst (inst)
    );

    initial begin
        $display("=== START TB IMEM ===");

        // Nạp một vài lệnh trực tiếp vào bộ nhớ để test
        // (Thay thế cho file program.hex)
        dut.mem[0] = 32'h00500093; // addi x1, x0, 5
        dut.mem[1] = 32'h00A00113; // addi x2, x0, 10
        dut.mem[2] = 32'h002081B3; // add  x3, x1, x2
        dut.mem[3] = 32'h00000013; // nop  (addi x0, x0, 0)

        // Test 1: Đọc lệnh tại địa chỉ PC = 0x00 (word 0)
        addr = 32'h00000000; #10;
        $display("PC=0x%h -> Inst=0x%h (Expect: 00500093 = addi x1,x0,5)", addr, inst);

        // Test 2: Đọc lệnh tại địa chỉ PC = 0x04 (word 1)
        addr = 32'h00000004; #10;
        $display("PC=0x%h -> Inst=0x%h (Expect: 00A00113 = addi x2,x0,10)", addr, inst);

        // Test 3: Đọc lệnh tại địa chỉ PC = 0x08 (word 2)
        addr = 32'h00000008; #10;
        $display("PC=0x%h -> Inst=0x%h (Expect: 002081B3 = add x3,x1,x2)", addr, inst);

        // Test 4: Đọc lệnh tại địa chỉ PC = 0x0C (word 3) - NOP
        addr = 32'h0000000C; #10;
        $display("PC=0x%h -> Inst=0x%h (Expect: 00000013 = nop)", addr, inst);

        // Test 5: Kiểm tra tính liên tục - quét qua nhiều địa chỉ
        addr = 32'h00000010; #10;
        $display("PC=0x%h -> Inst=0x%h (Expect: 00000013 = nop, vùng chưa nạp)", addr, inst);

        $display("=== END TB IMEM ===");
        $finish;
    end
endmodule
