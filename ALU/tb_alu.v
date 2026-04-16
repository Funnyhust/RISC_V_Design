`timescale 1ns / 1ps

module tb_alu;

    reg  [31:0] a;
    reg  [31:0] b;
    reg  [3:0]  alu_sel;
    wire [31:0] alu_out;
    reg  [63:0] op_symbol; // Khai báo ở đầu module để tránh lỗi biên dịch

    // Khởi tạo khối ALU
    alu dut (
        .a       (a),
        .b       (b),
        .alu_sel (alu_sel),
        .alu_out (alu_out)
    );

    // Khai báo lại các constant để dễ test
    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_SLL  = 4'b0010;
    localparam ALU_SLT  = 4'b0011;
    localparam ALU_SLTU = 4'b0100;
    localparam ALU_XOR  = 4'b0101;
    localparam ALU_SRL  = 4'b0110;
    localparam ALU_SRA  = 4'b0111;
    localparam ALU_OR   = 4'b1000;
    localparam ALU_AND  = 4'b1001;

    initial begin
        $display("=== START TB ALU ===");

        // =====================================================================
        // ĐOẠN TEST MẶC ĐỊNH (Chỉ chạy khi có +OP=ALL)
        // =====================================================================
        if ($test$plusargs("OP=ALL")) begin
            $display("--- RUNNING ALL DEFAULT TESTS ---");
            // Test 1: ADD
            a = 32'd150; b = 32'd50; alu_sel = ALU_ADD; #10;
            $display("ADD : %d + %d = %d (Expect: 200)", a, b, alu_out);

            // Test 2: SUB (sinh ra số âm)
            a = 32'd50; b = 32'd150; alu_sel = ALU_SUB; #10;
            $display("SUB : %d - %d = %d (Expect: -100 / 0xFFFFFF9C)", a, b, $signed(alu_out));

            // Test 3: SLT (So sánh có dấu: -100 < 50 -> Đúng = 1)
            a = 32'hFFFFFF9C; // -100
            b = 32'd50;       // 50
            alu_sel = ALU_SLT; #10;
            $display("SLT : -100 < 50 = %d (Expect: 1)", alu_out);

            // Test 4: SLTU (So sánh không dấu: 0xFFFFFF9C > 50 -> Sai = 0)
            alu_sel = ALU_SLTU; #10;
            $display("SLTU: 0xFFFFFF9C < 50 = %d (Expect: 0)", alu_out);

            // Test 5: SLL (Dịch trái logic)
            a = 32'h00000001; b = 32'd4; alu_sel = ALU_SLL; #10;
            $display("SLL : 1 << 4 = %d (Expect: 16)", alu_out);

            // Test 6: SRA (Dịch phải số học - phải bảo toàn bit dấu 1)
            a = 32'h80000000; // Bit cao nhất là 1
            b = 32'd4;        
            alu_sel = ALU_SRA; #10;
            $display("SRA : 0x80000000 >>> 4 = 0x%h (Expect: 0xf8000000)", alu_out);

            // Test 7: SRL (Dịch phải logic - điền 0 vào bit cao)
            alu_sel = ALU_SRL; #10;
            $display("SRL : 0x80000000 >> 4  = 0x%h (Expect: 0x08000000)", alu_out);

            // Test 8: Bitwise AND, OR, XOR
            a = 32'hF0F0F0F0; b = 32'h0F0F0F0F; 
            alu_sel = ALU_AND; #10;
            $display("AND : 0x%h", alu_out);
            alu_sel = ALU_OR;  #10;
            $display("OR  : 0x%h", alu_out);
            alu_sel = ALU_XOR; #10;
            $display("XOR : 0x%h", alu_out);
            $display("--- DEFAULT TESTS FINISHED ---\n");
        end

        // =====================================================================
        // CHẾ ĐỘ TRUYỀN THAM SỐ TỪ DÒNG LỆNH (INTERACTIVE)
        // Cách dùng: vvp alu_sim +A=10 +B=20 +OP=ADD
        // =====================================================================
        if ($test$plusargs("A") && $test$plusargs("B") && $test$plusargs("OP")) begin
            $display("\n--- INTERACTIVE TEST ---");
            if (!$value$plusargs("A=%d", a)) a = 0;
            if (!$value$plusargs("B=%d", b)) b = 0;
            
            if ($test$plusargs("OP=ADD"))      begin alu_sel = ALU_ADD;  op_symbol = "+";   end
            else if ($test$plusargs("OP=SUB")) begin alu_sel = ALU_SUB;  op_symbol = "-";   end
            else if ($test$plusargs("OP=SLL")) begin alu_sel = ALU_SLL;  op_symbol = "<<";  end
            else if ($test$plusargs("OP=SRL")) begin alu_sel = ALU_SRL;  op_symbol = ">>";  end
            else if ($test$plusargs("OP=SRA")) begin alu_sel = ALU_SRA;  op_symbol = ">>>"; end
            else if ($test$plusargs("OP=SLT")) begin alu_sel = ALU_SLT;  op_symbol = "< (s)"; end
            else if ($test$plusargs("OP=AND")) begin alu_sel = ALU_AND;  op_symbol = "&";   end
            else if ($test$plusargs("OP=OR"))  begin alu_sel = ALU_OR;   op_symbol = "|";   end
            else if ($test$plusargs("OP=XOR")) begin alu_sel = ALU_XOR;  op_symbol = "^";   end
            else                               begin alu_sel = ALU_ADD;  op_symbol = "?";   end

            #1;
            $display("DECIMAL: %d %s %d = %d", a, op_symbol, b, alu_out);
            $display("HEX    : 0x%h %s 0x%h = 0x%h", a, op_symbol, b, alu_out);
            $display("BINARY :");
            $display("   A: %b", a);
            $display("   B: %b", b);
            $display("   R: %b", alu_out);
            $display("------------------------\n");
        end

        $display("=== END TB ALU ===");
        $finish;
    end
endmodule