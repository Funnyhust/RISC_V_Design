`timescale 1ns / 1ps

module imem (
    input  wire [31:0] addr,
    output wire [31:0] inst
);

    // Bộ nhớ lệnh (Read-Only): 256 word = 1KB
    // Lưu trữ mã máy (machine code) dạng hex
    localparam MEM_DEPTH = 256;

    reg [31:0] mem [0:MEM_DEPTH-1];

    integer i;

    // Khởi tạo toàn bộ bộ nhớ = NOP (addi x0, x0, 0)
    // Sau đó nạp chương trình từ file hex (nếu có)
    initial begin
        for (i = 0; i < MEM_DEPTH; i = i + 1)
            mem[i] = 32'h00000013; // NOP
        $readmemh("program.hex", mem);
    end

    // Đọc lệnh: Địa chỉ byte (từ PC) -> chỉ số word (chia 4)
    // RISC-V RV32I: lệnh luôn word-aligned (4 byte)
    assign inst = mem[addr[9:2]];

endmodule
