`timescale 1ns/1ps
module tb_top;

    reg  [7:0]  A_ext, B_ext, SEL_ext;
    reg  [4:0]  freq_din;
    reg         freq_configdiv, freq_reset, freq_clk;
    reg         sys_clk, sys_reset;
    reg         validcmd, rw_ext;
    reg  [7:0]  mem_addr;
    reg         active,mode;

    wire        dataout, doutvalid, clktx, ctrl_busy;
    wire        accesmem, rwmem, transferdata, sampledata, busy;

    top uut (
        .A_ext(A_ext),
        .B_ext(B_ext),
        .SEL_ext(SEL_ext),
        .freq_din(freq_din),
        .freq_configdiv(freq_configdiv),
        .freq_reset(freq_reset),
        .freq_clk(freq_clk),
        .sys_clk(sys_clk),
        .sys_reset(sys_reset),
        .validcmd(validcmd),
        .rw_ext(rw_ext),
        .mem_addr(mem_addr),
      .mode(mode),
        .dataout(dataout),
        .doutvalid(doutvalid),
        .clktx(clktx),
      .ctrl_busy(ctrl_busy),.active(active)
    );


    initial sys_clk = 0;
    always #10 sys_clk = ~sys_clk;

    initial freq_clk = 0;
    always #7 freq_clk = ~freq_clk; 


    initial begin

        sys_reset = 1;
        freq_reset = 1;
        A_ext = 0; B_ext = 0; SEL_ext = 0;
        validcmd = 0; rw_ext = 0;
        mem_addr = 0; mode = 0;
        freq_din = 4'b0001; freq_configdiv = 0;

      
      //idle-scrie-idle
        #20;
        sys_reset = 0;
        freq_reset = 0;
      
      freq_configdiv=1;
		active=1;
        mode   = 1; 
        validcmd  = 1;
        rw_ext    = 1;
        A_ext     = 8'h05;
        B_ext     = 8'h01;
        SEL_ext   = 8'h05;
        mem_addr  = 8'h01;
        #20;
        validcmd  = 0;
        #60;

      
      //idle-read-sample tranceiver-start transfer tranceiver-wait tr done-idle
        mode   = 1;    
        validcmd  = 1;     
        rw_ext    = 0;    
        mem_addr  = 8'h01;
        #60;
        validcmd  = 0;
        #100;
//idle-sample tranceiver-start transfer-wait tra done-idle

        mode   = 0; 
        validcmd  = 1;
        #30;
        validcmd  = 0;
        #1000;
      

        $finish;
    end

    initial begin
        $dumpfile("tb_top.vcd");
        $dumpvars(0, tb_top);
    end

endmodule
