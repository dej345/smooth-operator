# smooth-operator
Softcore embedded processor for use on Altera Cyclone V SoC 5CSEMA5F31C6

**Algorithm**
The pseudocode essentially states:
1. Read i
2. Calculate convolution equation
3. Display Output
4. Repeat

with the convolution equation: S[i] = W[i-2]*K[0] + W[i-1]*K[1] + W[i]*K[2] + W[i+1]*K[3] + W[i+2]*K[4]

**Design**

Uses picoRISC with small decoder over NISC

**Pseudocode**

1. Wait by polling the switch SW8 until the index i is entered on the switches SW0-SW7. 
Wait while SW8=0. When SW8 becomes 1 (SW8=1) read the index i from SW0-SW7. 
2. Execute the Gaussian convolution equation for sample W[i] of the noisy waveform and 
display the result S[i] on LED0-LED7. 
3. Wait until SW8 becomes 0 while displaying the result. 
4. Go to step 1.