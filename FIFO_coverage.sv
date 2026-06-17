package FIFO_coverage_pkg;
    import FIFO_transaction_pkg::*;
    
    class FIFO_coverage;
    FIFO_transaction F_cvg_txn = new();

    covergroup cg;

            write_cp : coverpoint F_cvg_txn.wr_en;
            read_cp : coverpoint F_cvg_txn.rd_en;
            write_ack_cp : coverpoint F_cvg_txn.wr_ack;
            overflow_cp : coverpoint F_cvg_txn.overflow;
            full_cp : coverpoint F_cvg_txn.full;
            empty_cp : coverpoint F_cvg_txn.empty;
            almostfull_cp : coverpoint F_cvg_txn.almostfull;
            almostempty_cp : coverpoint F_cvg_txn.almostempty;
            underflow_cp : coverpoint F_cvg_txn.underflow;
    
    wr_rd_cross : cross write_cp, read_cp, write_ack_cp{
        illegal_bins wr_rd_inactive = binsof(write_cp) intersect {0} && binsof(read_cp) intersect {0} && binsof(write_ack_cp) intersect {1};
        illegal_bins wr_inactive_rd_active = binsof(write_cp) intersect {0} && binsof(read_cp) intersect {1} && binsof(write_ack_cp) intersect {1};
    }
    wr_rd_overflow_cross : cross write_cp, read_cp, overflow_cp {
        illegal_bins wr_rd_inactive = binsof(write_cp) intersect {0} && binsof(read_cp) intersect {0} && binsof(overflow_cp) intersect {1};
        illegal_bins wr_inactive_wr_active = binsof(write_cp) intersect {0} && binsof(read_cp) intersect {1} && binsof(overflow_cp) intersect {1};
    }
    wr_rd_underflow_cross : cross write_cp, read_cp, underflow_cp {
        illegal_bins wr_rd_inactive = binsof(write_cp) intersect {0} && binsof(read_cp) intersect {0} && binsof(underflow_cp) intersect {1};
        illegal_bins wr_active_rd_inactive = binsof(write_cp) intersect {1} && binsof(read_cp) intersect {0} && binsof(underflow_cp) intersect {1};
    }
    wr_rd_full_cross : cross write_cp, read_cp, full_cp {
        illegal_bins wr_rd_active_full = binsof(write_cp) intersect {1} && binsof(read_cp) intersect {1} && binsof(full_cp) intersect {1};
        illegal_bins wr_inactive_rd_active_full = binsof(write_cp) intersect {0} && binsof(read_cp) intersect {1} && binsof(full_cp) intersect {1};
    }
    wr_rd_empty_cross : cross write_cp, read_cp, empty_cp;
    wr_rd_almostfull_cross : cross write_cp, read_cp, almostfull_cp;
    wr_rd_almostempty_cross : cross write_cp, read_cp, almostempty_cp;
    endgroup

        function new ();
            cg = new();
        endfunction

        function void sample_data(FIFO_transaction F_txn);
            F_cvg_txn = F_txn;
            cg.sample();
        endfunction
    endclass
endpackage