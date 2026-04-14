`timescale 1ns/1ps

module tb_set_associative();

    localparam int BLK_WIDTH  = 4;
    localparam int WAY_CNT    = 4;
    localparam int ADDR_WIDTH = 32;

    logic                   clk_i;
    logic                   resetn_i;
    logic [ADDR_WIDTH-1:0]  wr_addr_i;
    logic [ADDR_WIDTH-1:0]  read_addr_i;
    logic [WAY_CNT-1:0]     wr_en_i;
    logic                   read_en_i;
    logic [BLK_WIDTH*8-1:0] data_i;
    logic                   hit_miss_o;
    logic [BLK_WIDTH*8-1:0] data_o;

    
    set_associative #(
        .BLK_WIDTH(BLK_WIDTH),
        .WAY_CNT(WAY_CNT),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) set_associative_inst (
        .clk_i(clk_i),
        .resetn_i(resetn_i),
        .wr_addr_i(wr_addr_i),
        .read_addr_i(read_addr_i),
        .wr_en_i(wr_en_i),
        .read_en_i(read_en_i),
        .data_i(data_i),
        .hit_miss_o(hit_miss_o),
        .data_o(data_o)
    );

    initial clk_i = 0;
    always #5 clk_i = ~clk_i;


    initial begin
        $dumpfile("set_wave.vcd");
        $dumpvars(0, tb_set_associative);
    end

    
    initial begin
        resetn_i   = 1'b0;
        wr_addr_i   = '0;
        read_addr_i = '0;
        wr_en_i     = '0;
        read_en_i   = 1'b0;
        data_i      = '0;

        #15;
        resetn_i = 1'b1;
        
        #5; 

        // 1. Запись в Set 0x05, Way 0, Tag 0xAAAAAA
        wr_addr_i = {24'hAAAAAA, 8'h05}; 
        data_i    = 32'hABABABAB;
        wr_en_i   = 4'b0001;
        #10;

        // 2. Чтение из Set 0x05, Tag 0xAAAAAA -> Ожидаем HIT
        wr_en_i     = 4'b0000;
        read_addr_i = {24'hAAAAAA, 8'h05};
        read_en_i   = 1'b1;
        #10;
        read_en_i   = 1'b0;

        // 3. Чтение из Set 0x05, Tag 0xBBBBBB -> Ожидаем MISS
        #10; 
        read_addr_i = {24'hBBBBBB, 8'h05};
        read_en_i   = 1'b1;
        #10;
        read_en_i   = 1'b0;

        // 4. Запись в Set 0x05, Way 1, Tag 0xBBBBBB
        #10;
        wr_addr_i = {24'hBB_BBBB, 8'h05};
        data_i    = 32'hCDCDCDCD;
        wr_en_i   = 4'b0010;
        #10;

        // 5. Чтение Set 0x05, Tag 0xBBBBBB -> Ожидаем HIT
        wr_en_i     = 4'b0000;
        read_addr_i = {24'hBB_BBBB, 8'h05};
        read_en_i   = 1'b1;
        #10;
        read_en_i   = 1'b0;

        // 6. Чтение Set 0x05, Tag 0xAA_AAAA -> Ожидаем HIT
        #10;
        read_addr_i = {24'hAA_AAAA, 8'h05};
        read_en_i   = 1'b1;
        #10;
        read_en_i   = 1'b0;

        #20;
        $finish;
    end

endmodule