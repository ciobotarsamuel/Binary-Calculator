module alu(
  input [7:0] a,
  input [7:0]b,
  input [3:0]sel,
  output reg[7:0]out,
  output reg[3:0]flag
  


);
reg[8:0] tmp;
  always @(*)begin
    out=8'b0;
    flag=4'b0000;
    case(sel)
      4'b0000:begin out=a+b;
      if(a+b>15)begin
        flag=4'b0010;
      end end
      4'b0001:begin out=a-b;
        if(a<b)begin
          flag=4'b1000;
        end end
      4'b0010:begin out=a*b;
      if(a>15&&b>15)begin
          flag=4'b0100;
      end end
      4'b0011:begin out=a/b;
        if(a<b)begin
          flag=4'b1000;
        end end
      4'b0100: begin
    	tmp = {1'b0, a} << b;
    	out = tmp[7:0];
    	flag[1] = tmp[8];
		end
		4'b0101: begin
   		tmp = {a, 1'b0} >> b;
    	out = tmp[8:1];
    	flag[1] = tmp[0];
		end
      4'b0110:out=a&b;
      4'b0111:out=a|b;
      4'b1000:out=a^b;
      4'b1001:out=~(a^b);
      4'b1010:out=~(a&b);
      4'b1011:out[0]=(a>b)?1:0;
      4'b1100:out[0]=(a==b)?1:0;
      4'b1101:begin out=8'b00000000;flag=4'b0000; end
      default: begin out=8'b0;
    			flag=4'b0000;
      end
      
      
    endcase
    
    
    
  end
 
  
endmodule
  
  
  module conc(
  input wire[7:0] a,b,c,
  input wire [3:0] d,e,
  output wire [31:0] out


);
  
 assign out={e,d,c,b,a};
endmodule

module serial_tranceiver#(
    parameter data_width = 8
)(
    input  wire clk,   
    input  wire clktx,
    input  wire reset,
    input  wire sample,
    input  wire starttx,
    input  wire [data_width-1:0] datain,
    output reg  dout,
    output reg  txbusy,
    output reg  txdone
);

reg [data_width-1:0] shiftreg;
reg [$clog2(data_width):0] bitcount;
reg txdone_clktx;
reg txdone_req;
always @(posedge clk or posedge reset) begin
    if (reset) begin
        shiftreg   <= 0;
        txdone     <= 0;
        txdone_req <= 0;
    end else begin
        if (sample && !starttx)
            shiftreg <= datain;

        if (txdone_req) begin
            txdone     <= 1;
            txdone_req <= 0;
        end else begin
            txdone <= 0;
        end
    end
end
always @(posedge clktx or posedge reset) begin
    if (reset) begin
        dout         <= 0;
        txbusy       <= 0;
        bitcount     <= 0;
        txdone_clktx <= 0;
    end else begin
        if (starttx && !sample && !txbusy) begin
            txbusy       <= 1;
            bitcount     <= data_width-1;
            txdone_clktx <= 0;
        end else if (txbusy) begin
            dout     <= shiftreg[data_width-1];
            shiftreg <= {shiftreg[data_width-2:0], 1'b0};
            if (bitcount == 0) begin
                txbusy       <= 0;
                txdone_clktx <= 1;
            end else begin
                bitcount <= bitcount - 1;
            end
        end
    end
end

always @(posedge clk or posedge reset) begin
    if (reset)
        txdone_req <= 0;
    else if (txdone_clktx)
        txdone_req <= 1;
end

endmodule

module freqdiv (
  input  wire [4:0] din,
  input  wire configdiv,
  input  wire reset,
  input  wire enable,
  input  wire clk,
  output reg clkout
);

  reg [4:0] t, counter;

  always @(posedge clk) begin
    if (reset) begin
      clkout<= 0;
      t<= 1;
      counter<= 0;
    end 
    else begin
      if (configdiv && !enable) begin
        t <= din;
      end

      if (enable) begin
        if (t == 0) begin
          clkout <= 0;
          counter <= 0;
        end
        else if (t == 1) begin
          //clkout <=clk;
        end
        else begin
          if (counter == (t - 1)) begin
            clkout  <= ~clkout;
            counter <= 0;
          end 
          else begin
            counter <= counter + 1;
          end
        end
      end 
      else begin
        clkout  <= 0;
        counter <= 0;
      end
    end
  end
  
  always @(clk) begin
    if (enable && t == 1)
        clkout <= clk;
end
endmodule

module memory#(parameter WIDTH=8)(
  input wire[31:0] Din,
  input wire[WIDTH-1:0] Addr,
  input wire R_W,Valid,Reset,Clk,
  output reg[31:0] Dout
);
  
  localparam k=1<<WIDTH;
  reg [31:0] mem[0:k-1];
  integer i;
  
  always @(posedge Clk or posedge Reset)begin


    
    if (Reset) begin
      
      for (i=0;i<k;i=i+1)begin
        mem[i]<=0;
      end
        Dout<=0;
      
    end 
    
    
    else  begin
    if(Valid) begin
        if(R_W) begin
            mem[Addr] <= Din;
        end else begin
            Dout <= mem[Addr];
        end
    end
end
    
    
  end
  
endmodule
/*
module el(
    input  wire ikey,
    input  wire reset,
    input  wire clk,
    input  wire valid,
    output reg  active,
    output reg  mode
);
  

    localparam [3:0] SECRET = 4'b0101;

    reg [3:0] tmp;
    reg [2:0] counter;
    reg reading;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        active <= 0;
        mode   <= 0;
    end
    else if (valid) begin
        active <= 1;
        mode   <= ikey; 
    end
    else begin
        active <= 0;
    end
end
        else begin
            if (valid && !reading) begin
                reading <= 1;
                counter <= 0;
                tmp     <= 4'b0000;
            end

            else if (reading) begin
                if (counter < 4) begin
                    tmp[counter] <= ikey;
                    counter <= counter + 1;
                end
                else if (counter == 4) begin
                    mode <= ikey;
                    active <= (tmp == SECRET);
                    reading <= 0;
                end
            end
        end
endmodule*/

module controller(
    input  wire clk,
    input  wire reset,
    input  wire valid,
    input  wire rw,
    input  wire txdone,
    input  wire active,
    input  wire mode,
    output reg  accesmem,
    output reg  rwmem,
    output reg  transferdata,
    output reg  busy,
    output reg  sampledata
);

    typedef enum reg [3:0] {
        IDLE            = 4'd0,
        WRITE_MEM       = 4'd1,
        SAMPLE_SERIAL   = 4'd2,
        START_TRANSFER  = 4'd3,
        WAIT_TX_DONE    = 4'd4,
        READ_MEM        = 4'd5,
        SAMPLE_AFTER_RD = 4'd6
    } state_t;

    state_t state, next_state;

    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= IDLE;
        else
            state <= next_state;
    end

    always @(*) begin
        accesmem     = 0;
        rwmem        = 0;
        transferdata = 0;
        sampledata   = 0;
        busy         = 0;
        next_state   = state;

        case (state)
            IDLE: begin
                if (valid && active && mode && rw)
                    next_state = WRITE_MEM;
                else if (valid && active && mode && !rw)
                    next_state = READ_MEM;
                else if (valid && active && !mode)
                    next_state = SAMPLE_SERIAL;
            end

            WRITE_MEM: begin
                busy     = 1;
                accesmem = 1;
                rwmem    = 1;
                if (valid && active && mode && rw)
                    next_state = WRITE_MEM;
                else
                    next_state = IDLE;
            end

            SAMPLE_SERIAL: begin
                busy       = 1;
                sampledata = 1;
                next_state = START_TRANSFER;
            end

            START_TRANSFER: begin
                busy         = 1;
                transferdata = 1;
                next_state   = WAIT_TX_DONE;
            end

            WAIT_TX_DONE: begin
                busy = 1;
                if (active && !txdone)
                    next_state = WAIT_TX_DONE;
                else if (txdone)
                    next_state = IDLE;
            end

            READ_MEM: begin
                busy     = 1;
                accesmem = 1;
                rwmem    = 0;
                next_state = SAMPLE_AFTER_RD;
            end

            SAMPLE_AFTER_RD: begin
                busy       = 1;
                sampledata = 1;
                next_state = START_TRANSFER;
            end

            default: next_state = IDLE;
        endcase
    end

endmodule


module top(
    input  wire [7:0]  A_ext,      
    input  wire [7:0]  B_ext,
    input  wire [7:0]  SEL_ext,

    input  wire [4:0]  freq_din,
    input  wire        freq_configdiv,
    input  wire        freq_reset,
    input  wire        freq_clk,

    input  wire        sys_clk,
    input  wire        sys_reset,

    input  wire        validcmd,
    input  wire        rw_ext,

    input  wire [7:0]  mem_addr,
    input  wire        active,   
    input  wire        mode,

    output wire        dataout,     
    output wire        doutvalid,   
    output wire        clktx,
    output wire        ctrl_busy
);

    wire [7:0]  muxinatmp;
    wire [7:0]  muxinbtmp;
    wire [7:0]  muxseltmp;

    wire [7:0]  alu_out;
    wire [3:0]  alu_flag;

    wire [31:0] concatenatorouttmp;
    wire [31:0] mem_dout;
    wire [31:0] txdintmp;

    wire        ctrl_accesmem;
    wire        ctrrwmemtmp;
    wire        ctrltransferdatatmp;
    wire        ctrl_sampledata;
    wire        txdone_sig;

    // M1
    assign muxinatmp =A_ext;

    // M2
    assign muxinbtmp =B_ext;

    // M3
    assign muxseltmp =SEL_ext;

    alu u_alu (
        .a   (muxinatmp),
        .b   (muxinbtmp),
        .sel (muxseltmp[3:0]),
        .out (alu_out),
        .flag(alu_flag)
    );

    conc u_conc (
        .a  (muxinatmp),
        .b  (muxinbtmp),
        .c  (alu_out),
        .d  (muxseltmp[3:0]),
        .e  (alu_flag),
        .out(concatenatorouttmp)
    );

    memory u_mem (
        .Din  (concatenatorouttmp),
        .Addr (mem_addr),
        .R_W  (ctrrwmemtmp),
        .Valid(ctrl_accesmem),
        .Reset(sys_reset),
        .Clk  (sys_clk),
        .Dout (mem_dout)
    );

    assign txdintmp = (mode) ? mem_dout : concatenatorouttmp;

    serial_tranceiver #(.data_width(32)) u_serial (
        .clk     (sys_clk),
        .clktx   (clktx),
        .reset   (sys_reset),
        .sample  (ctrl_sampledata),
        .starttx (ctrltransferdatatmp),
        .datain  (txdintmp),
        .dout    (dataout),
        .txbusy  (doutvalid),
        .txdone  (txdone_sig)
    );
  
    freqdiv u_freqdiv (
        .din      (freq_din),
        .configdiv(freq_configdiv),
        .reset    (freq_reset),
        .enable   (active),
        .clk      (freq_clk),
        .clkout   (clktx)
    );

    controller u_ctrl (
        .clk         (sys_clk),
        .reset       (sys_reset),
        .valid       (validcmd),
        .rw          (rw_ext),
        .txdone      (txdone_sig),
        .active      (active),
        .mode        (mode),
        .accesmem    (ctrl_accesmem),
        .rwmem       (ctrrwmemtmp),
        .transferdata(ctrltransferdatatmp),
        .busy        (ctrl_busy),
        .sampledata  (ctrl_sampledata)
    );

endmodule
