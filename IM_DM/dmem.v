`timescale 1ns / 1ps

module dmem (
    input  wire        clk,
    input  wire        mem_rw,     // 0: Read, 1: Write
    input  wire [2:0]  func3,      // Xác định loại truy xuất (Byte/Half/Word)
    input  wire [31:0] addr,
    input  wire [31:0] din,
    output reg  [31:0] dout
);

    // Bộ nhớ dữ liệu (Read/Write): 1024 byte, byte-addressable
    // Hỗ trợ Load/Store theo Byte, Halfword, Word (Little-Endian)
    localparam MEM_DEPTH = 1024;

    // Mã Funct3 cho Load/Store (Tham chiếu RISC-V ISA)
    localparam FUNC3_B  = 3'b000; // LB  / SB  (Byte, có dấu)
    localparam FUNC3_H  = 3'b001; // LH  / SH  (Halfword, có dấu)
    localparam FUNC3_W  = 3'b010; // LW  / SW  (Word)
    localparam FUNC3_BU = 3'b100; // LBU       (Byte, không dấu)
    localparam FUNC3_HU = 3'b101; // LHU       (Halfword, không dấu)

    reg [7:0] mem [0:MEM_DEPTH-1];

    integer i;

    // Khởi tạo toàn bộ bộ nhớ = 0
    initial begin
        for (i = 0; i < MEM_DEPTH; i = i + 1)
            mem[i] = 8'h00;
    end

    // Địa chỉ byte trong phạm vi bộ nhớ
    wire [9:0] byte_addr;
    assign byte_addr = addr[9:0];

    // === ĐỌC (Combinational) ===
    // Load: đọc từ bộ nhớ, mở rộng dấu (sign-extend) theo func3
    always @(*) begin
        case (func3)
            // LB: Đọc 1 byte, mở rộng dấu lên 32-bit
            FUNC3_B:  dout = {{24{mem[byte_addr][7]}}, mem[byte_addr]};

            // LH: Đọc 2 byte (Little-Endian), mở rộng dấu
            FUNC3_H:  dout = {{16{mem[byte_addr + 1][7]}}, mem[byte_addr + 1], mem[byte_addr]};

            // LW: Đọc 4 byte (Little-Endian)
            FUNC3_W:  dout = {mem[byte_addr + 3], mem[byte_addr + 2], mem[byte_addr + 1], mem[byte_addr]};

            // LBU: Đọc 1 byte, KHÔNG mở rộng dấu (zero-extend)
            FUNC3_BU: dout = {24'b0, mem[byte_addr]};

            // LHU: Đọc 2 byte (Little-Endian), KHÔNG mở rộng dấu
            FUNC3_HU: dout = {16'b0, mem[byte_addr + 1], mem[byte_addr]};

            default:  dout = 32'd0;
        endcase
    end

    // === GHI (Synchronous - cạnh lên clock) ===
    // Store: ghi vào bộ nhớ theo func3
    always @(posedge clk) begin
        if (mem_rw) begin
            case (func3)
                // SB: Ghi 1 byte
                FUNC3_B: mem[byte_addr] <= din[7:0];

                // SH: Ghi 2 byte (Little-Endian)
                FUNC3_H: begin
                    mem[byte_addr]     <= din[7:0];
                    mem[byte_addr + 1] <= din[15:8];
                end

                // SW: Ghi 4 byte (Little-Endian)
                FUNC3_W: begin
                    mem[byte_addr]     <= din[7:0];
                    mem[byte_addr + 1] <= din[15:8];
                    mem[byte_addr + 2] <= din[23:16];
                    mem[byte_addr + 3] <= din[31:24];
                end
            endcase
        end
    end

endmodule
