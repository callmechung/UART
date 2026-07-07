/*
Ref_clk = 50 Mhz 
Baud_rate = 9600 bps
 
bit_time = 50 Mhz / 9600 bps ~ 5208 = 0001_0100_0101_1000 (cycles)  
oversampling -> tick_time = 50 Mhz / (9600 bps * 16) ~ 325 = 0001_0100_0101 (cycles)
*/

module baud_rate_generator (
    input wire clk,
    input wire rst_n,
    output wire tick
  );

  reg [9:0] tick_count;

  always @(posedge clk or negedge rst_n) begin

    if (!rst_n) begin
      tick_count <= 0;
    end

    else begin
      if (tick_count == 77)
        tick_count <= 0;
      else
        tick_count <= tick_count + 1'b1;
    end

  end

  assign tick = (tick_count == 0) ? 1'b1 : 1'b0;

endmodule
