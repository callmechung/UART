`timescale 1ns/1ps

module uart_loopback_tb;

  reg clk;
  reg rst_n;

  // --- Tx ---
  reg tx_wr_en;
  reg [7:0] tx_data_in;
  wire tx_fifo_full;

  // --- Rx ---
  reg rx_rd_en;
  wire [7:0] rx_data_out;
  wire rx_fifo_empty;

  // --- Loopback wire ---
  wire tx_into_rx;


  // ==========================
  // =========  DUT  ==========
  // ==========================

  uart_top dut (
             .clk (clk),
             .rst_n (rst_n),
             // Create Loop
             .tx_pin (tx_into_rx),
             .rx_pin (tx_into_rx),
             .tx_wr_en (tx_wr_en),
             .tx_data_in (tx_data_in),
             .tx_fifo_full (tx_fifo_full),
             .rx_rd_en (rx_rd_en),
             .rx_data_out (rx_data_out),
             .rx_fifo_empty(rx_fifo_empty)
           );

  // 50MHz -> 20ns -> 1 pulse = 10ns
  always #10 clk = ~clk;

  initial begin
    clk = 0;
    rst_n = 0;
    tx_wr_en = 0;
    tx_data_in = 8'h00;
    rx_rd_en = 0;

    // Reset
    #100;
    rst_n = 1;
    #100;

    // Send data 'A'
    tx_data_in = 8'h41;
    tx_wr_en = 1;
    #20;
    tx_wr_en = 0;

    // Wait for 1.5ms
    #1500000;

    // CPU/MCU read the data from Rx_FIFO
    rx_rd_en = 1;
    #20;
    rx_rd_en = 0;

    #100;
    $finish;

  end

endmodule



