import shared_pkg::*;
import FIFO_transaction_pkg::*;

module FIFO_tb (FIFO_if.TEST fifo_if);
    FIFO_transaction obj_test = new();

    initial begin
        fifo_if.rst_n = 0;
        fifo_if.data_in = 0;
        fifo_if.wr_en = 0;
        fifo_if.rd_en = 0;
        repeat (2) @(negedge fifo_if.clk);
        fifo_if.rst_n = 1;

        repeat (10000) begin
            assert(obj_test.randomize());
            fifo_if.data_in = obj_test.data_in;
            fifo_if.rst_n = obj_test.rst_n;
            fifo_if.wr_en = obj_test.wr_en;
            fifo_if.rd_en = obj_test.rd_en;
            @(negedge fifo_if.clk);
        end
        test_finished = 1;
    end
endmodule 