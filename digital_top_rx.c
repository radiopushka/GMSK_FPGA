#include "./GFSK/modulator.h"
#include <ap_int.h>

#define MAX_SAMPLES 4096
#define MAX_OUT 1024

void adc_demod_top(
    // AXI‑Lite config
    ap_uint<32> *config,
    // BRAM for output characters (read by PS)
    ap_uint<8> output[MAX_OUT],
    // External ADC pins
    ap_uint<8> &adc_data_in,
    bool &adc_clock_out
) {
#pragma HLS INTERFACE s_axilite port=config bundle=ctrl
#pragma HLS INTERFACE s_axilite port=return bundle=ctrl
#pragma HLS INTERFACE bram port=output
#pragma HLS INTERFACE ap_none port=adc_data_in
#pragma HLS INTERFACE ap_none port=adc_clock_out

    static struct gfsk_demod demod_state;
    static short sample_buffer[MAX_SAMPLES];
    static char char_buffer[MAX_OUT];

    static enum { IDLE, SAMPLE, PROCESS } state = IDLE;
    static unsigned int sample_cnt = 0;
    static unsigned int total_samples = 0;
    static unsigned int counter = 0;
    static unsigned int divider = 0;
    static unsigned int carrier = 0;
    static unsigned int tx_rate = 0;
    static unsigned int s_rate = 0;

    // Read config registers
    ap_uint<32> start_bit = config[0];
    total_samples = config[1];          // number of samples to collect
    divider = config[2];                // clock divider: sys_clk / desired_sample_rate
    // ... other config for demodulator (carrier_freq, tx_rate, sample_rate)
    carrier = config[3];
    tx_rate = config[4];
    s_rate = config[5];


    // Initialize demodulator if needed (only once)
    static bool init_done = false;
    if (!init_done) {
        create_gfsk_demod(&demod_state, carrier, tx_rate, s_rate);
        init_done = true;
    }

    switch (state) {
        case IDLE:
            if (start_bit & 1) {
                sample_cnt = 0;
                counter = 0;
                state = SAMPLE;
            }
            break;

        case SAMPLE:
            // Generate ADC clock using divider
            if (counter == 0) {
                adc_clock_out = 1;   // rising edge
            }
            counter++;
            if (counter >= divider) {
                counter = 0;
                adc_clock_out = 0;   // falling edge
                // Sample data
                sample_buffer[sample_cnt] = adc_data_in;
                sample_cnt++;
                if (sample_cnt >= total_samples) {
                    state = PROCESS;
                }
            }
            break;

        case PROCESS:
            // Run demodulator on collected samples
            int chars = run_gfsk_demod(&demod_state, sample_buffer, char_buffer, total_samples);
            // Copy chars to output BRAM
            for (int i = 0; i < chars; i++) {
                output[i] = char_buffer[i];
            }
            config[6] = chars;   // write back number of chars
            config[7] = 1;       // done flag
            state = IDLE;
            break;
    }
}
