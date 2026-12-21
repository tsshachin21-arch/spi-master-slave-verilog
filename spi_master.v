module spi_master #(
    parameter DATA_WIDTH = 8,
    parameter CLK_DIV = 4
)(
    input  wire clk,
    input  wire rst,
    input  wire start,
    input  wire [DATA_WIDTH-1:0] tx_data,
    input  wire miso,
    output reg  [DATA_WIDTH-1:0] rx_data,
    output reg  sclk,
    output reg  cs_n,
    output reg  mosi,
    output reg  busy,
    output reg  done
);
    localparam IDLE     = 2'b00;
    localparam LOAD     = 2'b01;
    localparam TRANSFER = 2'b10;
    localparam COMPLETE = 2'b11;

    reg [1:0] state;
    reg [DATA_WIDTH-1:0] shift_tx;
    reg [DATA_WIDTH-1:0] shift_rx;
    reg [3:0] bit_cnt;
    reg [7:0] div_cnt;

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE; sclk <= 0; cs_n <= 1; mosi <= 0;
            busy <= 0; done <= 0; rx_data <= 0;
            shift_tx <= 0; shift_rx <= 0; bit_cnt <= 0; div_cnt <= 0;
        end else begin
            case (state)
                IDLE: begin
                    sclk <= 0; cs_n <= 1; busy <= 0; done <= 0;
                    if (start) begin
                        shift_tx <= tx_data;
                        busy <= 1;
                        state <= LOAD;
                    end
                end
                LOAD: begin
                    cs_n <= 0;
                    mosi <= shift_tx[DATA_WIDTH-1];
                    bit_cnt <= 0; div_cnt <= 0; sclk <= 0;
                    state <= TRANSFER;
                end
                TRANSFER: begin
                    if (div_cnt == CLK_DIV-1) begin
                        div_cnt <= 0;
                        sclk <= ~sclk;
                        if (sclk == 0) begin
                            shift_rx <= {shift_rx[DATA_WIDTH-2:0], miso};
                        end else begin
                            if (bit_cnt == DATA_WIDTH-1) begin
                                state <= COMPLETE;
                            end else begin
                                bit_cnt <= bit_cnt + 1;
                                mosi <= shift_tx[DATA_WIDTH-2-bit_cnt];
                            end
                        end
                    end else begin
                        div_cnt <= div_cnt + 1;
                    end
                end
                COMPLETE: begin
                    cs_n <= 1; sclk <= 0; busy <= 0; done <= 1;
                    rx_data <= shift_rx;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule
