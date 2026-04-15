`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/13/2026 07:36:33 PM
// Design Name: 
// Module Name: demodulator
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module demodulator(
input signed [0:10]fwd1,fwd2,bkwd1,bkwd2,b0,
input [0:7]in,
input [0:13] shiftera,
input [0:13] averaging,
input [0:13] shifterb,
input clk,
input rst,
output bit,
output sclock
    );
reg [0:7]adc_flop;

reg [0:13]shiftera_ten;
reg [0:13]shifterb_ten;
always @(posedge clk or negedge rst)begin
    adc_flop <= (rst)?in:0;
    
    if(!rst)begin
        shiftera_ten<=0;
        shifterb_ten<=0;
    end else begin 
        shiftera_ten<=(shiftera_ten>=6280)? shiftera_ten-6280:shiftera_ten + shiftera;
        shifterb_ten<=(shifterb_ten>=6280)? shifterb_ten-6280:shifterb_ten + shifterb;
    end
end



wire [0:38] fft_outa;
wire [0:38] fft_outb;
reg [0:38] fft_outar;
reg [0:38] fft_outbr;
fft fft_a(adc_flop,shiftera_ten,fft_outa);
fft fft_b(adc_flop,shifterb_ten,fft_outb);

reg [0:38] fft_averagea;
reg [0:38] fft_averagea_f;
reg [0:38] fft_averageb;
reg [0:38] fft_averageb_f;
wire nsclock;
reg [0:13] acounter;
wire[0:13] tcounter;
wire[0:13] pcounter;
assign pcounter=acounter+1;
assign tcounter = (pcounter>=averaging)? 0 : pcounter;
assign nsclock = acounter==0;
always @(posedge clk or negedge rst)begin
    fft_outar<=(rst)?fft_outa:0;
    fft_outbr<=(rst)?fft_outb:0;

    if(!rst)begin
        acounter<=0;
        fft_averagea<=0;
        fft_averageb<=0;
        fft_averagea_f<=0;
        fft_averageb_f<=0;
    end else begin
        acounter<=tcounter;
        if(acounter==0)begin
            fft_averagea_f<=fft_averagea;
            fft_averageb_f<=fft_averageb;
            fft_averagea<=fft_outar;
            fft_averageb<=fft_outbr;
        end else begin
            fft_averagea<={1'b0,fft_outar[0:37]}+{1'b0,fft_averagea[0:37]};
            fft_averageb<={1'b0,fft_outbr[0:37]}+{1'b0,fft_averageb[0:37]};
        end
    end
end
assign sclock=nsclock;

//for each fft bin, 4 instances of the FIR filter 
wire signed [0:38] fira1;
reg signed [0:38] fira1r;
bessel_filter bla1(.in(fft_averagea_f),.out(fira1),.fwd1(fwd1),.fwd2(fwd2),.bkwd1(bkwd1),.bkwd2(bkwd2),.b0(b0),.rst(rst),.clk(nsclock));
wire signed [0:38] fira2;
reg signed [0:38] fira2r;
bessel_filter bla2(.in(fira1r),.out(fira2),.fwd1(fwd1),.fwd2(fwd2),.bkwd1(bkwd1),.bkwd2(bkwd2),.b0(b0),.rst(rst),.clk(nsclock));
wire signed [0:38] fira3;
reg signed [0:38] fira3r;
bessel_filter bla3(.in(fira2r),.out(fira3),.fwd1(fwd1),.fwd2(fwd2),.bkwd1(bkwd1),.bkwd2(bkwd2),.b0(b0),.rst(rst),.clk(nsclock));
wire signed [0:38] fira4;
reg signed [0:38] fira4r;
bessel_filter bla4(.in(fira3r),.out(fira4),.fwd1(fwd1),.fwd2(fwd2),.bkwd1(bkwd1),.bkwd2(bkwd2),.b0(b0),.rst(rst),.clk(nsclock));

wire signed [0:38] firb1;
reg signed [0:38] firb1r;
bessel_filter blb1(.in(fft_averageb_f),.out(firb1),.fwd1(fwd1),.fwd2(fwd2),.bkwd1(bkwd1),.bkwd2(bkwd2),.b0(b0),.rst(rst),.clk(nsclock));
wire signed [0:38] firb2;
reg signed [0:38] firb2r;
bessel_filter blb2(.in(firb1r),.out(firb2),.fwd1(fwd1),.fwd2(fwd2),.bkwd1(bkwd1),.bkwd2(bkwd2),.b0(b0),.rst(rst),.clk(nsclock));
wire signed [0:38] firb3;
reg signed [0:38] firb3r;
bessel_filter blb3(.in(firb2r),.out(firb3),.fwd1(fwd1),.fwd2(fwd2),.bkwd1(bkwd1),.bkwd2(bkwd2),.b0(b0),.rst(rst),.clk(nsclock));
wire signed [0:38] firb4;
reg signed [0:38] firb4r;
bessel_filter blb4(.in(firb3r),.out(firb4),.fwd1(fwd1),.fwd2(fwd2),.bkwd1(bkwd1),.bkwd2(bkwd2),.b0(b0),.rst(rst),.clk(nsclock));

assign bit=fira4r >= firb4r;


//pipeline
always @(posedge nsclock or negedge rst) begin
  
    
    fira1r<=(rst)?fira1:0;
    fira2r<=(rst)?fira2:0;
    fira3r<=(rst)?fira3:0;
    fira4r<=(rst)?fira4:0;
    
    firb1r<=(rst)?firb1:0;
    firb2r<=(rst)?firb2:0;
    firb3r<=(rst)?firb3:0;
    firb4r<=(rst)?firb4:0;
end
endmodule
