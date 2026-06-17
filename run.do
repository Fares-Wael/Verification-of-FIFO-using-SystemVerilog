vlib work
vlog *v +cover -covercells
vsim -voptargs=+acc work.FIFO_top -cover
add wave *
add wave -position insertpoint  \
sim:/FIFO_top/fifo_if/data_in \
sim:/FIFO_top/fifo_if/rst_n \
sim:/FIFO_top/fifo_if/wr_en \
sim:/FIFO_top/fifo_if/rd_en \
sim:/FIFO_top/fifo_if/data_out \
sim:/FIFO_top/fifo_if/wr_ack \
sim:/FIFO_top/fifo_if/overflow \
sim:/FIFO_top/fifo_if/full \
sim:/FIFO_top/fifo_if/empty \
sim:/FIFO_top/fifo_if/almostfull \
sim:/FIFO_top/fifo_if/almostempty \
sim:/FIFO_top/fifo_if/underflow \
sim:/FIFO_top/monitor/sc
add wave /FIFO_top/dut/p1_assert /FIFO_top/dut/p2_assert /FIFO_top/dut/p3_assert /FIFO_top/dut/p4_assert /FIFO_top/dut/p5_assert /FIFO_top/dut/p6_assert /FIFO_top/dut/p7_assert /FIFO_top/dut/p8_assert /FIFO_top/dut/p9_assert /FIFO_top/dut/p10_assert /FIFO_top/dut/p11_assert /FIFO_top/dut/p12_assert /FIFO_top/dut/p13_assert /FIFO_top/dut/p14_assert /FIFO_top/TB/#ublk#182146786#15/immed__16
coverage save FIFO_top.ucdb -onexit -du work.FIFO
run -all
#quit -sim 