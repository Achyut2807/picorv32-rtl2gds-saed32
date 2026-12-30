// New, hand-encoded RV32I smoke program. No external firmware.
`timescale 1ns/1ps
module tb_picorv32;
  reg clk = 0, resetn = 0;
  always #1.5 clk = ~clk;
  wire trap, valid, instr;
  wire [31:0] addr, data;
  wire [3:0] strb;
  reg [31:0] rdata, scratch;
  integer cycles=0, stores=0, loads=0, stalls=0;
  wire ready = valid && (cycles % 3 != 0);
  picorv32 core(.clk(clk), .resetn(resetn), .trap(trap),
    .mem_valid(valid), .mem_instr(instr), .mem_ready(ready), .mem_addr(addr),
    .mem_wdata(data), .mem_wstrb(strb), .mem_rdata(rdata),
    .pcpi_wr(1'b0), .pcpi_rd(32'b0), .pcpi_wait(1'b0), .pcpi_ready(1'b0), .irq(32'b0));
  always @* begin
    case (addr)
      0:   rdata=32'h00700093; // addi x1,x0,7
      4:   rdata=32'h02300113; // addi x2,x0,35
      8:   rdata=32'h002081b3; // add x3,x1,x2
      12:  rdata=32'h10302023; // sw x3,256(x0)
      16:  rdata=32'h10002203; // lw x4,256(x0)
      20:  rdata=32'h00320463; // beq x4,x3,+8
      24:  rdata=32'h00000000; // illegal if branch not taken
      28:  rdata=32'h00120293; // addi x5,x4,1
      32:  rdata=32'h10502223; // sw x5,260(x0)
      36:  rdata=32'h0000006f; // jal x0,0
      256: rdata=scratch;
      default: rdata=0;
    endcase
  end
  initial begin
    repeat (6) @(negedge clk);
    resetn=1;
  end
  always @(posedge clk) if (resetn) begin
    cycles <= cycles+1;
    if (trap || cycles>500) $fatal(1,"Trap or timeout");
    if (valid && !ready) stalls <= stalls+1;
    if (ready && !instr) begin
      if (strb===4'hf) begin
        if (stores==0 && addr===256 && data===42) begin
          stores<=1;
          scratch<=data;
        end else if (stores==1 && addr===260 && data===43 && loads==1 && stalls>0) begin
          $display("PASS first=42 reload=42 signature=43 stores=2 loads=1 stalls=%0d",stalls);
          $finish;
        end else $fatal(1,"Bad store");
      end else if (strb===0 && addr===256 && stores==1 && scratch===42)
        loads<=loads+1;
      else $fatal(1,"Unexpected access");
    end
  end
endmodule
