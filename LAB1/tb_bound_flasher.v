`timescale 1ns/1ps

module testbench;
    reg clk, rst_n, flick;
    wire [15:0] lamp;
    parameter CYCLE = 10;

  bound_flasher uut (.clk(clk), .rst_n(rst_n), .flick(flick), .lamp(lamp));

    initial clk = 0;
    always #(CYCLE/2) clk = ~clk;

    initial begin
        // --- Phần sửa đổi để tạo file .trn ---
        $recordfile("waves.trn");  // Khởi tạo file bản ghi .trn
        $recordvars;               // Ghi lại tất cả các biến trong thiết kế
        // ------------------------------------

        // Giữ lại phần $dumpfile cũ nếu bạn vẫn muốn xuất file .vcd
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);

        rst_n = 0; flick = 0;
        #(CYCLE*2) rst_n = 1;
        #(CYCLE);
        flick = 1; #(CYCLE) flick = 0;

        wait(uut.state == 3'd3 && uut.pos == 7);
        #(CYCLE/2) rst_n = 0; 
        #(CYCLE*3) rst_n = 1;
        #(CYCLE*5);
        
        flick = 1;
        #(CYCLE) flick = 0;
        wait(uut.state == 3'd3 && uut.pos == 5);
        #1 flick = 1; #(CYCLE) flick = 0;
        wait(uut.state == 3'd3 && uut.pos == 10);
        #1 flick = 1; #(CYCLE) flick = 0;
        wait(uut.state == 3'd5 && uut.pos == 10);
        #1 flick = 1; #(CYCLE) flick = 0;

        wait(uut.state == 3'd0);
        #(CYCLE*10);
        flick = 1;

        #(CYCLE*500);
        $finish;
    end
endmodule