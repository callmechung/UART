module rx (
    input wire clk,
    input wire rst_n,
    input wire rx_async,        // after 2 D-FFs
    input wire baud_tick,       // from brg
    input wire full,            // from fifo
    output reg wr_en,           // into fifo
    output reg [7:0] data_out   // into fifo
  );

  parameter IDLE = 2'b00;
  parameter START = 2'b01;
  parameter DATA = 2'b10;
  parameter STOP = 2'b11;

  reg [1:0] cur_state;
  reg [2:0] bit_count;
  reg [3:0] tick_count;
  reg [7:0] shift_reg;

  reg rx_1; // DFF1
  reg rx_2; // DFF2

  // 2-FF Synchronizer
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      rx_1 <= 1'b1;
      rx_2 <= 1'b1;
    end
    else begin
      rx_1 <= rx_async;
      rx_2 <= rx_1;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      cur_state <= IDLE;
      bit_count <= 0;
      tick_count <= 0;
      shift_reg <= 0;
      wr_en <= 1'b0;
      data_out <= 0;
    end
    else begin
      case (cur_state)

        IDLE: begin
          wr_en <= 1'b0;
          if (rx_2 == 0) begin
            cur_state <= START;
            tick_count <= 0;
            bit_count <= 0;
            shift_reg <= 0;
          end
          else begin
            cur_state <= IDLE;
          end
        end

        START: begin
          wr_en <= 1'b0;
          if (baud_tick == 1) begin
            // Man in the Middle
            if (tick_count == 4'd7) begin
              // double check - avoid glitch
              if (rx_2 == 0) begin
                cur_state <= DATA;
                tick_count <= 0;
                bit_count <= 0;
              end
              else begin
                cur_state <= IDLE;
              end
            end
            else begin
              tick_count <= tick_count + 1'b1;
            end
          end
        end

        DATA: begin
          if (baud_tick == 1'b1) begin
            if (tick_count == 4'd15) begin
              if (bit_count == 3'd7) begin
                cur_state <= STOP;
                shift_reg <= {rx_2, shift_reg[7:1]};
                tick_count <= 0;
              end
              else begin
                shift_reg <= {rx_2, shift_reg[7:1]};
                bit_count <= bit_count + 1'b1;
                tick_count <= 0;
              end
            end
            else begin
              tick_count <= tick_count + 1'b1;
            end
          end
        end

        STOP: begin
          if (baud_tick == 1'b1) begin
            if (tick_count == 15) begin
              if (rx_2 == 1'b1) begin
                cur_state <= IDLE;
                tick_count <= 0;

                if (!full) begin
                  wr_en <= 1'b1;
                  data_out <= shift_reg;
                end

              end
              else begin
                cur_state <= IDLE;
                tick_count <= 0;
              end
            end
            else begin
              tick_count <= tick_count + 1'b1;
            end
          end
        end


      endcase
    end
  end

endmodule
