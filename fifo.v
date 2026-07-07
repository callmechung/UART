module fifo (
    input wire clk,
    input wire rst_n,
    input wire wr_en,
    input wire rd_en,
    input wire [7:0] data_in,
    output wire [7:0] data_out,
    output wire full,
    output wire empty
  );

  reg [3:0] wr_ptr;
  reg [3:0] rd_ptr;

  reg [7:0] mem [0:7];

  integer i;

  always @(posedge clk or negedge rst_n) begin

    if (rst_n == 0) begin
      for (i = 0; i < 8; i = i + 1) begin
        mem[i] <= 8'b0;
      end
      wr_ptr <= 4'b0;
      rd_ptr <= 4'b0;
    end

    else begin
      // write mode
      if (wr_en && !full) begin
        mem[wr_ptr[2:0]] <= data_in;
        wr_ptr <= wr_ptr + 1'b1;
      end

      // read mode
      if (rd_en && !empty) begin
        rd_ptr <= rd_ptr + 1'b1;
      end
    end
  end

  assign data_out = mem[rd_ptr[2:0]];
  assign full = (wr_ptr[2:0] == rd_ptr[2:0]) && (wr_ptr[3] != rd_ptr[3]);
  assign empty = (wr_ptr == rd_ptr);

endmodule
