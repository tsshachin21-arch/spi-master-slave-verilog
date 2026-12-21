`timescale 1ns/1ps
module spi_tb;
    reg clk = 0, rst = 1, start = 0;
    reg [7:0] master_tx, slave_tx;
    wire [7:0] master_rx, slave_rx;
    wire sclk, cs_n, mosi, miso, busy, master_done, slave_done;
    integer pass = 0, fail = 0, test_no = 0;

    always #5 clk = ~clk;

    spi_master dut_master (
        .clk(clk), .rst(rst), .start(start), .tx_data(master_tx),
        .miso(miso), .rx_data(master_rx), .sclk(sclk), .cs_n(cs_n),
        .mosi(mosi), .busy(busy), .done(master_done)
    );

    spi_slave dut_slave (
        .clk(clk), .rst(rst), .sclk(sclk), .cs_n(cs_n), .mosi(mosi),
        .tx_data(slave_tx), .rx_data(slave_rx), .miso(miso), .done(slave_done)
    );

    task run_test(input [7:0] m_data, input [7:0] s_data);
        begin
            test_no = test_no + 1;
            master_tx = m_data;
            slave_tx  = s_data;
            @(negedge clk); start = 1;
            @(negedge clk); start = 0;
            wait (master_done == 1);
            @(posedge clk); #1;
            if (master_rx === s_data && slave_rx === m_data) begin
                pass = pass + 1;
                $display("Test %0d PASS: Master sent %h, Slave sent %h", test_no, m_data, s_data);
            end else begin
                fail = fail + 1;
                $display("Test %0d FAIL: Expected M_rx=%h S_rx=%h, Got M_rx=%h S_rx=%h",
                         test_no, s_data, m_data, master_rx, slave_rx);
            end
            repeat (5) @(posedge clk);
        end
    endtask

    initial begin
        $dumpfile("spi_wave.vcd");
        $dumpvars(0, spi_tb);
        repeat (5) @(posedge clk);
        rst = 0;
        repeat (5) @(posedge clk);

        run_test(8'hA5, 8'h3C);
        run_test(8'h00, 8'hFF);
        run_test(8'hFF, 8'h00);
        run_test(8'h55, 8'hAA);
        run_test(8'hAA, 8'h55);
        run_test(8'h12, 8'h34);
        run_test(8'hF0, 8'h0F);
        run_test(8'h96, 8'h69);

        $display("RESULT: %0d PASS, %0d FAIL out of %0d tests", pass, fail, test_no);
        $finish;
    end
endmodule
