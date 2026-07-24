The software is mostly intended for reference interferogram manipulation and preparation for the analysis. 
Unfortunately, it is written in MATLAB, but I am working on translating it into open source software (Python).

The main script is 'zavrsni_rad_skripta.m', the other ones are functions used in the main one.

1. Function 'autoCrop.m': automatically crops the darkest lines on the four edges of the image. Once it reaches a dark line
bellow the threshold, it stops cutting.
2. Function 'interferoWL.m': calculates the wavelength/frequency of the fringes, wavelength is given in pixels, average wavelength
, so it is not an integer (one bright firnge + one dark firnge).
3. Function 'fDFT2': neat function for a 2D Fourier transform, nothing special, but all the abs and real and other oftenly
forgotten aditions to a clasic fft2 are added for elegance.
4. Function 'bpdiskf.m': creates a disk like band-pass filter. It can be adjusted with the radius of the inner dark ring,
a.k.a. the one that shuts of low frequencies, and the radious of the outer one, the bright one, when adjusted, points which
higher frequencies should be shut down.
