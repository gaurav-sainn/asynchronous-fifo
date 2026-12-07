`timescale 1ns/1ps

module async_fifo
#(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 3
)
(
    input                     wr_clk,
    input                     rd_clk,
    input                     rst,

    input                     wr_en,
    input                     rd_en,

    input  [DATA_WIDTH-1:0]   din,

    output reg [DATA_WIDTH-1:0] dout,

    output                    full,
    output                    empty
);

localparam DEPTH = (1 << ADDR_WIDTH);

//--------------------------------------------------
// Memory
//--------------------------------------------------
reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

//--------------------------------------------------
// Binary and Gray Pointers
//--------------------------------------------------
reg [ADDR_WIDTH:0] wptr_bin;
reg [ADDR_WIDTH:0] rptr_bin;

reg [ADDR_WIDTH:0] wptr_gray;
reg [ADDR_WIDTH:0] rptr_gray;

//--------------------------------------------------
// Synchronizers
//--------------------------------------------------
reg [ADDR_WIDTH:0] wq1_rptr, wq2_rptr;
reg [ADDR_WIDTH:0] rq1_wptr, rq2_wptr;

//--------------------------------------------------
// Binary to Gray Function
//--------------------------------------------------
function [ADDR_WIDTH:0] bin2gray;
    input [ADDR_WIDTH:0] bin;
    begin
        bin2gray = bin ^ (bin >> 1);
    end
endfunction

//--------------------------------------------------
// Synchronize Read Pointer into Write Domain
//--------------------------------------------------
always @(posedge wr_clk or posedge rst)
begin
    if (rst)
    begin
        wq1_rptr <= 0;
        wq2_rptr <= 0;
    end
    else
    begin
        wq1_rptr <= rptr_gray;
        wq2_rptr <= wq1_rptr;
    end
end

//--------------------------------------------------
// Synchronize Write Pointer into Read Domain
//--------------------------------------------------
always @(posedge rd_clk or posedge rst)
begin
    if (rst)
    begin
        rq1_wptr <= 0;
        rq2_wptr <= 0;
    end
    else
    begin
        rq1_wptr <= wptr_gray;
        rq2_wptr <= rq1_wptr;
    end
end

//--------------------------------------------------
// Write Logic
//--------------------------------------------------
wire [ADDR_WIDTH:0] wptr_bin_next;
wire [ADDR_WIDTH:0] wptr_gray_next;

assign wptr_bin_next =
        wptr_bin + (wr_en & ~full);

assign wptr_gray_next =
        bin2gray(wptr_bin_next);

always @(posedge wr_clk or posedge rst)
begin
    if (rst)
    begin
        wptr_bin  <= 0;
        wptr_gray <= 0;
    end
    else
    begin
        wptr_bin  <= wptr_bin_next;
        wptr_gray <= wptr_gray_next;

        if (wr_en && !full)
            mem[wptr_bin[ADDR_WIDTH-1:0]] <= din;
    end
end

//--------------------------------------------------
// Read Logic
//--------------------------------------------------
wire [ADDR_WIDTH:0] rptr_bin_next;
wire [ADDR_WIDTH:0] rptr_gray_next;

assign rptr_bin_next =
        rptr_bin + (rd_en & ~empty);

assign rptr_gray_next =
        bin2gray(rptr_bin_next);

always @(posedge rd_clk or posedge rst)
begin
    if (rst)
    begin
        rptr_bin  <= 0;
        rptr_gray <= 0;
        dout      <= 0;
    end
    else
    begin
        rptr_bin  <= rptr_bin_next;
        rptr_gray <= rptr_gray_next;

        if (rd_en && !empty)
            dout <= mem[rptr_bin[ADDR_WIDTH-1:0]];
    end
end

//--------------------------------------------------
// Empty Logic
//--------------------------------------------------
assign empty =
       (rptr_gray_next == rq2_wptr);

//--------------------------------------------------
// Full Logic
//--------------------------------------------------
assign full =
       (wptr_gray_next ==
        {~wq2_rptr[ADDR_WIDTH:ADDR_WIDTH-1],
          wq2_rptr[ADDR_WIDTH-2:0]});

endmodule