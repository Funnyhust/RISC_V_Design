`timescale 1ns / 1ps

module alu (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  alu_sel,
    output reg  [31:0] alu_out
);

    // Bảng mã ALUSel (Tham chiếu theo RV32I Base Instruction Set)
    // =========================================================================
    // ĐỊNH NGHĨA MÃ QUY ƯỚC (LOCAL PARAMETERS)
    // localparam: Là hằng số chỉ có hiệu lực bên trong module này.
    // Mục đích: Giúp code dễ đọc hơn thay vì dùng các con số 0, 1, 2... vô nghĩa.
    // Các giá trị 4-bit này sẽ tương ứng với tín hiệu 'alu_sel' từ Control Unit.
    // =========================================================================
    localparam ALU_ADD  = 4'b0000; // Phép cộng
    localparam ALU_SUB  = 4'b0001; // Phép trừ
    localparam ALU_SLL  = 4'b0010; // Dịch trái logic (Shift Left Logical)
    localparam ALU_SLT  = 4'b0011; // So sánh bé hơn - Có dấu (Set Less Than)
    localparam ALU_SLTU = 4'b0100; // So sánh bé hơn - Không dấu (Set Less Than Unsigned)
    localparam ALU_XOR  = 4'b0101; // Phép XOR từng bit
    localparam ALU_SRL  = 4'b0110; // Dịch phải logic (Shift Right Logical)
    localparam ALU_SRA  = 4'b0111; // Dịch phải số học (Shift Right Arithmetic - giữ bit dấu)
    localparam ALU_OR   = 4'b1000; // Phép OR từng bit
    localparam ALU_AND  = 4'b1001; // Phép AND từng bit
    localparam ALU_COPY_B = 4'b1010; // Lấy thẳng giá trị B (Bypass - dùng cho lệnh LUI)
    // =========================================================================

    always @(*) begin
        case (alu_sel)
            ALU_ADD:  alu_out = a + b;
            ALU_SUB:  alu_out = a - b;
            
            // Dịch bit: RISC-V RV32I chỉ lấy 5 bit cuối của rs2 làm lượng dịch
            ALU_SLL:  alu_out = a << b[4:0];
            ALU_SRL:  alu_out = a >> b[4:0];
            
            // Dịch số học (bảo toàn dấu): Cần ép kiểu $signed
            ALU_SRA:  alu_out = $signed(a) >>> b[4:0];
            
            // So sánh có dấu và không dấu
            ALU_SLT:  alu_out = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            ALU_SLTU: alu_out = (a < b) ? 32'd1 : 32'd0;
            
            // Logic thao tác bit
            ALU_XOR:  alu_out = a ^ b;
            ALU_OR:   alu_out = a | b;
            ALU_AND:  alu_out = a & b;
            
            ALU_COPY_B: alu_out = b;
            
            default:  alu_out = 32'd0;
        endcase
    end

endmodule