module FIFO_top ();
    bit clk;

    initial begin
        clk = 0;
        forever begin
            #25 clk = ~ clk;
        end
    end

    FIFO_if fifo_if (clk);

    FIFO dut (fifo_if);

    FIFO_tb TB (fifo_if);

    FIFO_monitor monitor (fifo_if);

endmodule