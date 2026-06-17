import FIFO_transaction_pkg::*;
import FIFO_scoreboard_pkg::*;
import FIFO_coverage_pkg::*;
import shared_pkg::*;

module FIFO_monitor (FIFO_if.MONITOR fifo_if);
    FIFO_transaction tr = new();
    FIFO_scoreboard sc = new();
    FIFO_coverage co = new();


    initial begin
        
        forever begin
            
            @(negedge fifo_if.clk);
            tr.data_in = fifo_if.data_in;
            tr.rst_n = fifo_if.rst_n;
            tr.wr_en = fifo_if.wr_en;
            tr.rd_en = fifo_if.rd_en;
            tr.data_out = fifo_if.data_out;
            tr.wr_ack = fifo_if.wr_ack;
            tr.overflow = fifo_if.overflow;
            tr.full = fifo_if.full;
            tr.empty = fifo_if.empty;
            tr.almostfull = fifo_if.almostfull;
            tr.almostempty = fifo_if.almostempty;
            tr.underflow = fifo_if.underflow;

            fork
                begin 
                    co.sample_data(tr);
                end

                begin
                    @(posedge fifo_if.clk);
		            #10;
                    sc.check_data(tr);
                end
            join

            if (test_finished == 1) begin
                $display ("At the end of the test : correct_count = %0d , error_count = %0d", correct_count, error_count);
                $stop;
            end
        end
    end
endmodule 