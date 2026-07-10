module uart_top (
    // --- System ---
    input wire          clk,
    input wire          rst_n,

    // --- Physical Pins ---
    input wire          rx_pin,
    output wire         tx_pin,
    //output wire         tx_pin_her,

    // --- Interface to CPU/MCU ---
    //      -- Transmit --
    //input wire          tx_wr_en,
    //input wire [7:0]    tx_data_in,     // CPU/MCU --> FIFO
    output wire         tx_fifo_full,

    //      -- Receive --
    //input wire          rx_rd_en,       // CPU/MCU --> FIFO
    output wire [7:0]   rx_data_out,    // Rx_FIFO --> CPU/MCU
    output wire         rx_fifo_empty

  );

  // =========================================
  // ============= Internal Wires ============
  // =========================================

  wire baud_tick;

  // --- Tx Path ---
  wire tx_rd_en;                // Tx_FSM --> Tx_FIFO
  wire tx_fifo_empty;           // Tx_FIFO --> Tx_FSM
  wire [7:0] tx_data_into_FSM;  // Tx_FIFO --> Tx_FSM
  wire tx_ready;

  // --- Rx Path ---
  wire rx_wr_en;                // Rx_FSM --> Rx_FIFO
  wire rx_fifo_full;            // Rx_FIFO --> Rx_FSM
  wire [7:0] rx_data_into_FIFO; // Rx_FSM --> Rx_FIFO

  // --- Echo ---
  wire tx_wr_en = ~rx_fifo_empty && !tx_fifo_full;
  wire rx_rd_en = ~rx_fifo_empty && !tx_fifo_full;
  wire [7:0] tx_data_in = rx_data_out;

  //assign tx_pin_her = tx_pin;



  // =========================================
  // ========== Instantiate Modules ==========
  // =========================================

  // --- Baud Rate Generator ---
  baud_rate_generator brg (
                        .clk (clk),
                        .rst_n (rst_n),
                        .tick (baud_tick)
                      );

  // --- Tx_FIFO ---
  fifo tx_fifo (
         .clk (clk),
         .rst_n (rst_n),
         .wr_en (tx_wr_en),
         .rd_en (tx_rd_en),
         .data_in (tx_data_in),
         .data_out (tx_data_into_FSM),
         .full (tx_fifo_full),
         .empty(tx_fifo_empty)
       );

  tx tx_unit (
       .clk (clk),
       .rst_n (rst_n),
       .start (~tx_fifo_empty),
       .baud_tick (baud_tick),
       .data_in (tx_data_into_FSM),
       .rd_en (tx_rd_en),
       .tx (tx_pin),
       .ready (tx_ready)
     );

  // --- Rx_FIFO ---
  fifo rx_fifo (
         .clk (clk),
         .rst_n (rst_n),
         .wr_en (rx_wr_en),
         .rd_en (rx_rd_en),
         .data_in (rx_data_into_FIFO),
         .data_out (rx_data_out),
         .full (rx_fifo_full),
         .empty (rx_fifo_empty)
       );

  rx rx_unit (
       .clk (clk),
       .rst_n (rst_n),
       .baud_tick (baud_tick),
       .rx_async (rx_pin),
       .full (rx_fifo_full),
       .wr_en (rx_wr_en),
       .data_out (rx_data_into_FIFO)
     );

endmodule
