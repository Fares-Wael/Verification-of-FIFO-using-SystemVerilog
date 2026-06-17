////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: FIFO Design 
// 
////////////////////////////////////////////////////////////////////////////////
module FIFO(FIFO_if.DUT fifo_if);
// parameter FIFO_WIDTH = 16;
// parameter FIFO_DEPTH = 8;
// input [FIFO_WIDTH-1:0] data_in;
// input clk, rst_n, wr_en, rd_en;
// output reg [FIFO_WIDTH-1:0] data_out;
// output reg wr_ack, overflow;
// output full, empty, almostfull, almostempty, underflow;
 
localparam max_fifo_addr = $clog2(fifo_if.FIFO_DEPTH);

reg [fifo_if.FIFO_WIDTH-1:0] mem [fifo_if.FIFO_DEPTH-1:0];

reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
reg [max_fifo_addr:0] count;

//WRITE OPERATION

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (! fifo_if.rst_n) begin
		wr_ptr <= 0;
		fifo_if.wr_ack <= 0; //WAS MISSING
		fifo_if.overflow <= 0; //WAS MISSING
	end
	else if (fifo_if.wr_en && (count < fifo_if.FIFO_DEPTH)) begin
		mem[wr_ptr] <= fifo_if.data_in;
		fifo_if.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
	end
	else begin 
		fifo_if.wr_ack <= 0; 
		if (fifo_if.full && fifo_if.wr_en)
			fifo_if.overflow <= 1;
		else
			fifo_if.overflow <= 0;
	end 
end 

//READ OPERATION

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (! fifo_if.rst_n) begin
		rd_ptr <= 0; 
		fifo_if.underflow <= 0; //WAS MISSING
		fifo_if.data_out <= 0; //WAS MISSING
	end
	else if (fifo_if.rd_en && (count != 0)) begin
		fifo_if.data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
	end
// 	UNDERFLOW CASE WAS MISSING
	else begin
		if (fifo_if.empty && fifo_if.rd_en)
			fifo_if.underflow <= 1;
		else
			fifo_if.underflow <= 0;
	end 
end 

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (! fifo_if.rst_n) begin
		count <= 0;
	end
	else begin
		if	( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b10) && (! fifo_if.full)) 
			count <= count + 1;
		else if ( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b01) && (! fifo_if.empty))
			count <= count - 1;
		else if (({fifo_if.wr_en, fifo_if.rd_en} == 2'b11) && fifo_if.full)
            count <= count - 1; //WAS MISSING, FIFO is full, READ and Write are Enabled so count should Decrease
		else if (({fifo_if.wr_en, fifo_if.rd_en} == 2'b11) && fifo_if.empty)
            count <= count + 1; //WAS MISSING, FIFO is empty, READ and Write are Enabled so count should Increase
	end
end

assign fifo_if.full = (count == fifo_if.FIFO_DEPTH) ? 1 : 0;
assign fifo_if.empty = (count == 0) ? 1 : 0;
//Underflow and Overflow are already handled in the write and read operations So i removed them from here
assign fifo_if.almostfull = (count == (fifo_if.FIFO_DEPTH-1)) ? 1 : 0;
assign fifo_if.almostempty = (count == 1) ? 1 : 0;

property p1;
	@(posedge fifo_if.clk) (! fifo_if.rst_n) |=> ((wr_ptr === 0) && (rd_ptr === 0) && (count === 0));
endproperty

property p2;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n) (fifo_if.wr_en && ! fifo_if.full) |=> (fifo_if.wr_ack);
endproperty

property p3;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n) (fifo_if.wr_en && fifo_if.full) |=> (fifo_if.wr_ack === 0);
endproperty

property p4;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n) (fifo_if.wr_en && fifo_if.full) |=> (fifo_if.overflow);
endproperty

property p5;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n) (fifo_if.rd_en && fifo_if.empty) |=> (fifo_if.underflow);
endproperty

property p6;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n) (count == 0) |-> (fifo_if.empty);
endproperty

property p7;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n) (count == fifo_if.FIFO_DEPTH) |-> (fifo_if.full);
endproperty

property p8;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n) (count == fifo_if.FIFO_DEPTH - 1) |-> (fifo_if.almostfull)
endproperty

property p9;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n) (count == 1) |-> (fifo_if.almostempty);
endproperty

property p10;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n) 
	(fifo_if.wr_en && ! fifo_if.rd_en && ! fifo_if.full) |=> ($stable(rd_ptr) && ((wr_ptr == $past(wr_ptr) + 1'b1) || ($past(wr_ptr) ==7 && wr_ptr == 0)) && (count == $past(count) + 1'b1));
endproperty

property p11;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n)
	(! fifo_if.wr_en && fifo_if.rd_en && ! fifo_if.empty) |=> ($stable(wr_ptr) && ((rd_ptr == $past(rd_ptr) + 1'b1) || ($past(rd_ptr) ==7 && rd_ptr == 0)) && (count == $past(count) - 1'b1));
endproperty

property p12;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n)
	(fifo_if.wr_en && fifo_if.rd_en && fifo_if.full) |=> ($stable(wr_ptr) && ((rd_ptr == $past(rd_ptr) + 1'b1) || ($past(rd_ptr) ==7 && rd_ptr == 0)) && (count == $past(count) - 1'b1));
endproperty

property p13;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n)
	(fifo_if.wr_en && fifo_if.rd_en && fifo_if.empty) |=> ($stable(rd_ptr) && ((wr_ptr == $past(wr_ptr) + 1'b1) || ($past(wr_ptr) ==7 && wr_ptr == 0)) && (count == $past(count) + 1'b1));
endproperty

property p14;
	@(posedge fifo_if.clk) disable iff (! fifo_if.rst_n)
	(! fifo_if.wr_en && ! fifo_if.rd_en && ! fifo_if.full && ! fifo_if.empty) |=> ($stable(wr_ptr) && $stable(rd_ptr) && $stable(count));
endproperty
	  
p1_assert : assert property (p1);
p2_assert : assert property (p2);
p3_assert : assert property (p3);
p4_assert : assert property (p4);
p5_assert : assert property (p5);
p6_assert : assert property (p6);
p7_assert : assert property (p7);
p8_assert : assert property (p8);
p9_assert : assert property (p9);
p10_assert : assert property (p10);
p11_assert : assert property (p11);
p12_assert : assert property (p12);
p13_assert : assert property (p13);
p14_assert : assert property (p14);

p1_cover : cover property (p1);
p2_cover : cover property (p2);
p3_cover : cover property (p3);
p4_cover : cover property (p4);
p5_cover : cover property (p5);
p6_cover : cover property (p6);
p7_cover : cover property (p7);
p8_cover : cover property (p8);
p9_cover : cover property (p9);
p10_cover : cover property (p10);
p11_cover : cover property (p11);
p12_cover : cover property (p12);
p13_cover : cover property (p13);
p14_cover : cover property (p14);

endmodule 