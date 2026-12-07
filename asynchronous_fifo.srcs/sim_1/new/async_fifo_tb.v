`timescale 1ns/1ps

module async_fifo_tb;

reg wr_clk;
reg rd_clk;
reg rst;

reg wr_en;
reg rd_en;

reg [7:0] din;

wire [7:0] dout;

wire full;
wire empty;

//--------------------------------------------------
// DUT
//--------------------------------------------------
async_fifo #(
    .DATA_WIDTH(8),
    .ADDR_WIDTH(3)
)
dut
(
    .wr_clk (wr_clk),
    .rd_clk (rd_clk),
    .rst    (rst),

    .wr_en  (wr_en),
    .rd_en  (rd_en),

    .din    (din),

    .dout   (dout),

    .full   (full),
    .empty  (empty)
);

//--------------------------------------------------
// Write Clock
// 100 MHz
//--------------------------------------------------
initial
begin
    wr_clk = 0;
    forever #5 wr_clk = ~wr_clk;
end

//--------------------------------------------------
// Read Clock
// 62.5 MHz
//--------------------------------------------------
initial
begin
    rd_clk = 0;
    forever #8 rd_clk = ~rd_clk;
end

//--------------------------------------------------
// Stimulus
//--------------------------------------------------
initial
begin

    rst   = 1;
    wr_en = 0;
    rd_en = 0;
    din   = 0;

    #30;
    rst = 0;

    //------------------------------------------------
    // WRITE DATA
    //------------------------------------------------

    repeat(6)
    begin
        @(posedge wr_clk);

        wr_en = 1;

        din = din + 8'd10;
    end

    @(posedge wr_clk);
    wr_en = 0;

    //------------------------------------------------
    // WAIT
    //------------------------------------------------

    #50;

    //------------------------------------------------
    // READ DATA
    //------------------------------------------------

    @(posedge rd_clk);
    rd_en = 1;

    repeat(6)
    begin
        @(posedge rd_clk);
    end

    rd_en = 0;

    #100;

    $finish;

end

//--------------------------------------------------
// Monitor
//--------------------------------------------------
initial
begin
    $monitor(
    "TIME=%0t WR=%b RD=%b DIN=%d DOUT=%d FULL=%b EMPTY=%b",
    $time,
    wr_en,
    rd_en,
    din,
    dout,
    full,
    empty
    );
end

endmodule