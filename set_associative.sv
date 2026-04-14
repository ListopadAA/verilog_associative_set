module set_associative #(
    parameter int  BLK_WIDTH      = 4,
    parameter int  WAY_CNT        = 4,
    parameter int  ADDR_WIDTH     = 32,
    parameter int  SET_IND_WIDTH  = 8,
    localparam int TAG_WIDTH      = ADDR_WIDTH - SET_IND_WIDTH,
    localparam int NUM_SETS       = 1 << SET_IND_WIDTH
) (
    input  logic                   clk_i,
    input  logic                   resetn_i,
    input  logic [ADDR_WIDTH-1:0]  wr_addr_i,
    input  logic [ADDR_WIDTH-1:0]  read_addr_i,
    input  logic [WAY_CNT-1:0]     wr_en_i,
    input  logic                   read_en_i,
    input  logic [BLK_WIDTH*8-1:0] data_i,
    output logic                   hit_miss_o,
    output logic [BLK_WIDTH*8-1:0] data_o
);


    logic                   valid_mem [0:NUM_SETS-1][0:WAY_CNT-1];
    logic [TAG_WIDTH-1:0]   tag_mem   [0:NUM_SETS-1][0:WAY_CNT-1];
    logic [BLK_WIDTH*8-1:0] data_mem  [0:NUM_SETS-1][0:WAY_CNT-1];

    logic [BLK_WIDTH*8-1:0] data;
    logic                   hit;

    wire [SET_IND_WIDTH-1:0] rd_set = read_addr_i[SET_IND_WIDTH-1:0];
    wire [TAG_WIDTH-1:0]     rd_tag = read_addr_i[ADDR_WIDTH-1:SET_IND_WIDTH];

    wire [SET_IND_WIDTH-1:0] wr_set = wr_addr_i[SET_IND_WIDTH-1:0];
    wire [TAG_WIDTH-1:0]     wr_tag = wr_addr_i[ADDR_WIDTH-1:SET_IND_WIDTH];


    always_comb begin
        data = '0;
        hit = 1'b0;
        
        for (int w = 0; w < WAY_CNT; w++) begin
            if (valid_mem[rd_set][w] && (tag_mem[rd_set][w] == rd_tag)) begin
                data = data_mem[rd_set][w];
                hit = 1'b1;
            end
        end
    end


    always_ff @(posedge clk_i) begin
        if (!resetn_i) begin
            for (int s = 0; s < NUM_SETS; s++) begin
                for (int w = 0; w < WAY_CNT; w++) begin
                    valid_mem[s][w] <= 1'b0;
                    tag_mem[s][w] <= '0;
                    data_mem[s][w] <= '0;
                end
            end
            data_o <= '0;
            hit_miss_o <= 1'b0;
        end else begin
            for (int w = 0; w < WAY_CNT; w++) begin
                if (wr_en_i[w]) begin
                    valid_mem[wr_set][w] <= 1'b1;
                    tag_mem[wr_set][w] <= wr_tag;
                    data_mem[wr_set][w] <= data_i;
                end
            end

            if (read_en_i) begin
                data_o <= data;
                hit_miss_o <= hit;
            end
        end
    end

endmodule