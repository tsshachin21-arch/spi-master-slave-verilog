module spi_slave #(
    parameter DATA_WIDTH = 8
)(
    input  wire clk,
    input  wire rst,
    input  wire sclk,
    input  wire cs_n,
    input  wire mosi,
    input  wire [DATA_WIDTH-1:0] tx_data,
    output reg  [DATA_WIDTH-1:0] rx_data,
    output reg  miso,
    output reg  done
);
    reg [DATA_WIDTH-1:0] shift_tx;
    reg [DATA_WIDTH-1:0] shift_rx;
    reg [3:0] bit_cnt;
    reg prev_sclk;
    reg prev_cs_n;

    always @(posedge clk) begin
        if (rst) begin
            shift_tx <= 0; shift_rx <= 0; rx_data <= 0;
            miso <= 0; done <= 0; bit_cnt <= 0;
            prev_sclk <= 0; prev_cs_n <= 1;
        end else begin
            prev_sclk <= sclk;
            prev_cs_n <= cs_n;

            if (prev_cs_n && !cs_n) begin
                shift_tx <= tx_data;
                miso <= tx_data[DATA_WIDTH-1];
                shift_rx <= 0;
                bit_cnt <= 0;
                done <= 0;
            end else if (!cs_n) begin
                if (!prev_sclk && sclk) begin
                    shift_rx <= {shift_rx[DATA_WIDTH-2:0], mosi};
                    if (bit_cnt == DATA_WIDTH-1) begin
                        rx_data <= {shift_rx[DATA_WIDTH-2:0], mosi};
                        done <= 1;
                    end
                end
                if (prev_sclk && !sclk) begin
                    if (bit_cnt < DATA_WIDTH-1) begin
                        bit_cnt <= bit_cnt + 1;
                        shift_tx <= {shift_tx[DATA_WIDTH-2:0], 1'b0};
                        miso <= shift_tx[DATA_WIDTH-2];
                    end
                end
            end
        end
    end
endmodule
