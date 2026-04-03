#ifndef LPF_H
#define LPF_H

struct IIR{
    int size;
    float input_ring[2];
    float* input_ring_end;
    float* input_ring_ctr;
    float output_ring[2];
    float* output_ring_end;
    float* output_ring_ctr;
    float feedback[2];
    float* feedback_end;
    float feedfwd[2];
    float* feedfwd_end;
    float b0;
};

void create_IIR(struct IIR* lpf,int sizea,int sizeb,float fwd_cf,float bk_cf);

void create_Butterworth(struct IIR* filter,float ftarg,float fs);

void create_Bessel(struct IIR* filter,float ftarg,float fs);

float calculate_lpf(struct IIR* lpf, float in);

void set_lpf_coeff(struct IIR* lpf, float* fwd_cf,float* bk_cf,float b0);

#endif
