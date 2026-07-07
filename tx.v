module tx (
    input wire clk,
    input wire rst_n,
    input wire start,
    input wire baud_tick,
    input wire [7:0] data_in,
    output reg rd_en,
    output reg tx,
    output reg ready
  );


  parameter IDLE = 2'b00;
  parameter START = 2'b01;
  parameter DATA = 2'b10;
  parameter STOP = 2'b11;

  reg [1:0] cur_state;
  //reg [1:0] next_state;

  reg [3:0] tick_count; // count 15 ticks
  reg [2:0] bit_count; // count transmitted bit - 8 bits
  reg [7:0] shift_reg;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      // STATE
      cur_state <= IDLE;
      // OUTPUT
      tx <= 1'b1;
      rd_en <= 1'b0;
      ready <= 1'b1;
      // VALUE
      tick_count <= 0;
      bit_count <= 0;
      shift_reg <= 0;
    end
    else begin
      case (cur_state)

        IDLE: begin
          tx <= 1'b1;

          if (start == 1'b1) begin
            cur_state <= START;

            rd_en <= 1'b1;
            ready <= 1'b0;
            tick_count <= 0;
            bit_count <= 0;
            shift_reg <= data_in;
            
          end
          else begin
            cur_state <= IDLE;

            tx <= 1'b1;
            rd_en <= 1'b0;
          end
        end

        START: begin
          tx <= 0;
          rd_en <= 1'b0;

          if (baud_tick == 1'b1) begin
            if (tick_count == 4'd15) begin
              tick_count <= 0;
              cur_state <= DATA;
            end
            else begin
              tick_count <= tick_count + 1'b1;
            end
          end

        end

        DATA: begin
          tx <= shift_reg[0];

          if (baud_tick == 1'b1) begin
            if (tick_count == 4'd15) begin
              if (bit_count == 3'd7) begin
                tick_count <= 0;
                cur_state <= STOP;
              end
              else begin
                tick_count <= 0;
                bit_count <= bit_count + 1'b1;
                shift_reg <= shift_reg >> 1;
              end
            end
            else begin
              tick_count <= tick_count + 1'b1;
            end
          end

        end

        STOP: begin
          tx <= 1'b1;

          if (baud_tick == 1'b1) begin
            if (tick_count == 15) begin
              cur_state <= IDLE;
              tick_count <= 0;
              ready <= 1;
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
