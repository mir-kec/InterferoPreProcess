function [TalasnaDuzina,Intenzitet,x,realna_1d,x_wl] = interferoWL(I_rot)
% F-ja uzima rotiranu sliku, a izbacuje talasnu duzinu pruga
% zajedno uz lineout intenziteta po centru slike ----> Intenzitet/x, 
% po zelji moze se izvuci i plot prisutnosti talasnih duzina 
% sa talasnim duzinama -----> realna_1d/x_wl

% Lineout, horizontala
[m_r,n_r]=size(I_rot);  % dimenzije rotirane slike
c_m_r=round(m_r/2);         % sredina u redovima
x=1:n_r;
Intenzitet=zeros(1,n_r);
for i=1:n_r
    % usrednjavanje, pet linija debljine jednog pxl po celoj horizonatli 
    suma=double(I_rot(c_m_r-1,i))+double(I_rot(c_m_r,i))+double(I_rot(c_m_r+1,i))+double(I_rot(c_m_r-2,i))+double(I_rot(c_m_r+2,i));
    Intenzitet(i)=suma/5;
end

FT_1d=fft(Intenzitet);    % FT lineout-a, 1D signal

FT_1d(n_r-round(n_r/2):n_r)=0;  % unistavanje druge polovine, negativne freq
FT_1d(1:5)=0;                   % unistavanje prvih par artefakata
x_wl=1./(x./n_r);            % pretvaranje ose u talasnu duzinu
realna_1d=real(FT_1d);
maxaca_vrednost_1d=max(realna_1d);  % trazenje freq sa najvecim udelom
maxaca_koord_1d=find(realna_1d==maxaca_vrednost_1d);
TalasnaDuzina=1/(maxaca_koord_1d/n_r); % talasna duzina, 1/freq

end