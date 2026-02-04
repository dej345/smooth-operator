# smooth-operator
Softcore embedded processor for use on Altera Cyclone V SoC 5CSEMA5F31C6

**Algorithm**
The pseudocode essentially states:
1. Read i
2. Calculate convolution equation
3. Display Output
4. Repeat

with the convolution equation: S[i] = W[i-2]*K[0] + W[i-1]*K[1] + W[i]*K[2] + W[i+1]*K[3] + W[i+2]*K[4]

**Design Approach**

Currently using a working sample version of a picoMIPS processor.

It was synthesised only with the simple prog.hex provided meaning, the hardware resources being used are
much less than would be for the Gaussian Smoothing Algorithm.

**TODO**
* Make C program that implements Gaussian smoothing
* Parse by hand the C program into assembly
* Test with current processor

Once I evaluate the performance of the current processor, we will by deduction improve the next design.

**Notes**

These are notes I have taken during lectures which are worth considering, although not currently relevant
to what I am working on at the moment.
* Basic core design approach is ALU -> GPR -> Decoder -> Prog Mem -> Prog Counter
* Enhance with possibly: RAM, I/O, mul + shift, subroutine call + return.
* If-else-then for conditional statements to ensure combinational logic is synthesised.