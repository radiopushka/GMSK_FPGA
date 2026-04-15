`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/15/2026 02:22:22 AM
// Design Name: 
// Module Name: tb_digital_top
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

`timescale 1ns / 1ps

module tb_digital_top();

// Parameters
parameter CLK_PERIOD = 10;   // ns
parameter FILE_NAME = "/home/ivan/school/CEN571/project/demod_test";  // change to your file path

// Signals
reg         clk;
reg         rst;
reg         drst;
reg  [0:7]  in;
reg  [0:7]  address;
wire [0:7]  data;
wire        d_clocked;

// Instantiate the DUT
digital_top #(
    .reg_size(50)
) dut (
    .in(in),
    .clk(clk),
    .rst(rst),
    .drst(drst),
    .address(address),
    .data(data),
    .d_clocked(d_clocked)
);

// Clock generation
initial begin
    clk = 0;
    forever #(CLK_PERIOD/2) clk = ~clk;
end

// Reset generation: rst low for first 10 ns
initial begin
    rst = 1;          // initially high, will be overridden
    #0 rst = 0;       // low at time 0
    #10 rst = 1;      // release after 10 ns
end

// drst always 0
initial drst = 0;

// File reading and stimulus
integer fd, bytes_read, samples_read;
reg [7:0] low_byte, high_byte;
reg signed [15:0] pcm_sample;
reg [7:0] sample_8bit;
reg [0:7] addr_counter;
reg loop_stop=1;

initial begin
    // Open the raw PCM file (16-bit little-endian)
    fd = $fopen(FILE_NAME, "rb");
    if (fd == 0) begin
        $display("ERROR: Could not open file %s", FILE_NAME);
        $finish;
    end

    // Initialize
    in = 0;
    address = 0;
    addr_counter = 0;

    // Wait for reset to finish
    @(negedge rst);   // wait for rst to go high (after 10 ns)
    @(posedge clk);   // align to clock edge

    // Read samples until EOF
    
    while (!$feof(fd)&loop_stop) begin
        // Read two bytes (little-endian: low byte first)
        bytes_read = $fread(low_byte, fd, 1);
        if (bytes_read != 1) loop_stop=0;
        bytes_read = $fread(high_byte, fd, 1);
        if (bytes_read != 1) loop_stop=0;

        if(loop_stop) begin
        // Combine into 16-bit signed sample
        pcm_sample = {high_byte, low_byte}/2 + 32768;

        // Convert to 8-bit by taking the high byte
        // (preserves sign and gives approximate scaling)
        sample_8bit = pcm_sample/129;   // directly the MSB

        // Drive inputs
        in = sample_8bit;
        address = addr_counter;    // optional address pattern
        addr_counter = addr_counter + 1;
        end
        // Wait for one clock cycle
        @(posedge clk);
    end

    $display("End of file reached. %d samples processed.", addr_counter);
    $fclose(fd);
    $finish;
end

// Optional: monitor outputs
initial begin
    $monitor("Time=%0t, in=%h, address=%h, data=%h, d_clocked=%b",
             $time, in, address, data, d_clocked);
end

endmodule