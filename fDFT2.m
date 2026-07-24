function [Amplituda,Phase,rekonstrukcija] = fDFT2(I,a,filtar)
% Joseph Fourier - Transformation (fDFT2)
% pravilna FT po mom proslom eksperimentisanju sa interfero
[m,n]=size(I);
Ift=fftshift(fft2(I,a,a));   % uvek podesiti na sledeci veci stepen 2

Amplituda=abs(Ift);
Phase=angle(Ift);
% primena filtra
Amplituda=Amplituda.*filtar;
Phase=Phase.*filtar;

% rekonstrukcija            ifftshift je povratak usled siftovanja nakon
                          % transformacija, otklanja sahosvke pruge
rekonstrukcija=real(ifft2(ifftshift((Amplituda.*exp(1i*Phase))))); 
rekonstrukcija=uint16(rekonstrukcija(1:m,1:n));
end