// sample c code that will be parsed (by hand) into assembly

#include <stdio.h>
#include <stdint.h>

#define MAX_SAMPLES 256

int8_t W[MAX_SAMPLES];  // Input samples
int8_t S[MAX_SAMPLES];  // Output samples
int num_samples = 0;

//  5-point Gaussian kernel: [0.1358, 0.2284, 0.2717, 0.2284, 0.1358]
//  they are scaled by 7 bits resulting in 8-bit integer part (unsigned)
const uint8_t kernel[5] = {17, 29, 35, 29, 17};


void read_hex_file(const char *filename);
void convolution();


int main(){
    read_hex_file("../wave.hex");
    convolution();

    return 0;
}


void read_hex_file(const char *filename){
    FILE *file = fopen(filename, "r");
    if (!file){
        perror("Error opening file");
        return;
    }

    char line[256];
    num_samples = 0;

    while (fgets(line, sizeof(line), file) && num_samples < MAX_SAMPLES){
        // comment lines
        if (line[0] == '/' || line[0] == '\n' || line[0] == '\r' || line[0] == ' ')
            continue;
        
        // parse hex values (8-bit 2's complement)
        unsigned int value;
        if (sscanf(line, "%x", &value) == 1){
            W[num_samples] = (int8_t)value;
            num_samples++;
        }
    }

    fclose(file);
}


void convolution(){
    /*
    S[i] = W[i-2]*K[0] + W[i-1]*K[1] + W[i]*K[2] 
    + W[i+1]*K[3] + W[i+2]*K[4]
    */
   
}