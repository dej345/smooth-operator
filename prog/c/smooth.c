// sample c code that will be parsed (by hand) into assembly

#include <stdio.h>
#include <stdint.h>

#define MAX_SAMPLES 256

// global variables easier to parse in assembly
int8_t W[MAX_SAMPLES];
int8_t S[MAX_SAMPLES];
int num_samples = 0;

//  5-point Gaussian kernel: [0.1358, 0.2284, 0.2717, 0.2284, 0.1358]
//  they are scaled by 7 bits resulting in 8-bit integer part (unsigned)
const uint8_t K[5] = {17, 29, 35, 29, 17};


void read_hex_file(const char *filename);
void convolution(uint8_t i);
void save_to_csv(const char *filename);


int main(){
    read_hex_file("../wave.hex"); // 1. read i
    for (int i = 2; i < 254; i++){
        convolution(i); // 2. calculate convolution equation
        printf("W[%3d]  =  0x%02X  =  %4d   S[%3d] =  0x%02X  =  %4d\n",  // 3. output 
       i, (uint8_t)W[i], W[i], 
       i, (uint8_t)S[i], S[i]);
    }

    // ignore when parsing
    save_to_csv("../../docs/wave.csv"); // save to cvs file for excel comparison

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
        // ignore comment lines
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


///////////////////////////////////////////////////////
///    S[i] = W[i-2]*K[0] + W[i-1]*K[1] + W[i]*K[2] 
///           + W[i+1]*K[3] + W[i+2]*K[4]
///////////////////////////////////////////////////////
void convolution(uint8_t i){
    // calculation
    int16_t tmp = 0; // temporary sum is 16-bit

    int8_t term0 = (int8_t)((W[i-2]*K[0]) >> 7);  // extract [14:7] per multiply
    int8_t term1 = (int8_t)((W[i-1]*K[1]) >> 7);
    int8_t term2 = (int8_t)((W[i]*K[2]) >> 7);
    int8_t term3 = (int8_t)((W[i+1]*K[3]) >> 7);
    int8_t term4 = (int8_t)((W[i+2]*K[4]) >> 7);
    
    S[i] = term0 + term1 + term2 + term3 + term4;
}

// Save calculated results to a .csv file to process in excel.
void save_to_csv(const char *filename){
    FILE *file = fopen(filename, "w");
    if (!file){
        perror("Error creating CSV file");
        return;
    }
    
    // Write header row
    fprintf(file, "i,W_hex,W_dec,S_hex,S_dec\n");
    
    // Write all samples
    for (int i = 0; i < num_samples; i++){
        fprintf(file, "%d,0x%02X,%d,0x%02X,%d\n",
                i,
                (uint8_t)W[i], W[i],
                (uint8_t)S[i], S[i]);
    }
    
    fclose(file);
    printf("\nSaved %d samples to %s\n", num_samples, filename);
}