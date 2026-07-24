%% Sekcija 1. neutrino imitation, prosecna debljina pruga +
%  pravac propagacije; tehnike: discrete lineout + Fourier analysis
clc
clear
close all

%%%%%%%%% Discrete lineout problem %%%%%%%%%
   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

I=imread("C:\ETF\4. Godina\VII Семестар\СДОС, Гавровска\Финални пројекат, интерферо\Data\03.03.2026\Michelson_et_48_ref_01.tiff");
I_org=I;

I=autoCrop(I,0.2);


%% Joseph Fourier - Transformation (fDFT2)
a=4096; % najveci stepen dvojke >= od vece dimenzije slike
ones_filtar=ones(a,a);
[Amplituda,Phase,I_recnstr]=fDFT2(I,a,ones_filtar);

Amplituda_img=log(1+Amplituda);
maxaca_amp=max(Amplituda_img,[],"all");
Amplituda_img=Amplituda_img*(1/maxaca_amp);


%% Procena ugla-pravca propagacije 
avg_log_FT=mean(Amplituda_img,'all');

centar_r=a/2;   
centar_c=a/2;
                %%%%%% Ubijanje nultog reda (DC) %%%%%%

a_kill=14;   % dimenzije kvadrata oko DC koje se ubijaju
Amplituda_img(centar_r-a_kill:centar_r+a_kill,centar_c-a_kill:centar_c+a_kill)=0;
leva_polovina_amp=Amplituda_img(:,1:centar_c+1);

%% test maxaci, da li uvek ima samo dve nakon ubijanja DC?
main_f_max=max(leva_polovina_amp,[],'all');
[maxaca_r,maxaca_c]=find(leva_polovina_amp==main_f_max);

if length(maxaca_r)>1   % za slucaje kada je alpha blisko +-pi/2
                        % uzima se da je +pi/2
    maxaca_r=maxaca_r(1);
    maxaca_c=maxaca_c(1);
end
% ubi maksaci, provera:
leva_polovina_amp(maxaca_r,maxaca_c)=0; % works!
Amplituda_img(maxaca_r,maxaca_c)=0;
% racunanje ugla kao arctg((maxaca_r-centar_r)/(maxaca_c-centar_r))
% gde ce alpha biti negativno za donju polovinu, a pozitivno za gornju
% polovinu amplitude frekvencijske slike
alpha=atand((maxaca_r-centar_r)/(maxaca_c-centar_c));

%%%%%%%%%% Rotiranje rekonstrukcije, test: %%%%%%%%%%
I_recnstr=imrotate(I_recnstr,alpha);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Lineout, horizontala
[TalasnaDuzina,Intesity,x,realna_1d]=interferoWL(I_recnstr);

[m_r,n_r]=size(I_recnstr);
figure;
plot(x,Intesity,LineWidth=1.1)
xlim([1 n_r]);
xlabel('Pozicija')
ylabel('Intenzitet')
title('Horizontalni lineout, usrednjena mapa inteziteta')

figure;
plot(x./n_r,realna_1d,LineWidth=1,Color=[0.7 0.2 0.2])
title('Fourier Transform: linout inteziteta')
xlabel('Normalizovana frekvencija')
ylabel('Mera prisutnosti frekvencije')

%% Prikaz
% Razlika_org_FT=abs(I-I_recnstr);
% Ako je previse mracno, ne zaboravi da u 
% fDFT2 promenis uint8<-->uint16

figure;
subplot(2,2,1); imshow(I); title('Originalna slika')
subplot(2,2,2); imshow(I_recnstr); title('Rekonstrukcija + rotacija')
subplot(2,2,3); imshow(Amplituda_img,[]); title('Amplituda 2D Fourier-ovog spektra')
subplot(2,2,4); imshow(Phase,[]); title('Faza FT')

figure;
mesh(Amplituda_img(a/2-100:a/2+100,a/2-100:a/2+100))
title('Anuliranje nultog reda (DC) i pronalzak glavne frekvencije')





%% Sekcija 2. kvalitet interferograma - Mishelson-ov kontrast

sr_vrednost_I=mean(I,'all');
maxaca_I=double(max(I,[],'all'));
[m,n]=size(I);
m_pola=round(m/2);      % kropovanje slike zarad tacnijeg racunanja
n_pola=round(n/2);      % kontrasta, par desetina gore, dole, levo, desno
m_desetina=round(m/10); % od centra slika
n_desetina=round(n/10);

no_desetina=1;
uintX=65535; % za uint8 = 255; za uint16 = 65535
I_zA_Contrast=double(I(m_pola-no_desetina*m_desetina:m_pola+no_desetina*m_desetina,n_pola-no_desetina*n_desetina:n_pola+no_desetina*n_desetina))./uintX;

I_bw_w=imbinarize(I_zA_Contrast);
I_bw_b=1-I_bw_w;
%%%%%% racunanje kontrasta: CM=(Imax-Imin)/(Imax+Imin) %%%%%%
Bela_Maska=I_bw_w.*I_zA_Contrast;
Crna_maska=I_bw_b.*I_zA_Contrast;

Imin=mean(Crna_maska,'all'); % prosecan intezitet crne pruge
Imax=mean(Bela_Maska,'all'); % prosecan intezitet bele pruge

CM=(Imax-Imin)/(Imax+Imin); % Michelson-ov kontrast
CM_text = sprintf('$C_M = \\frac{I_{max} - I_{min}}{I_{max} + I_{min}} = %.4f$', CM);

%% Prikaz

%%%%%%%%% Ne zaboravi da povecas br. kod CM exporgrtgraphics %%%%%%%%%
A=figure;
A.Position =[400, 50, 800, 570];
subplot(2,2,1); imshow(I); title('Originalna slika')
subplot(2,2,2); imshow(I_zA_Contrast); title('Kropovana slika zarad racunanja kontrasta')
subplot(2,2,3); imshow(I_bw_b); title('Binerizacija Otsu-ovim pragom, crne pruge, maska')
subplot(2,2,4); imshow(Crna_maska); title('Crna maska primenjena na originalnu sliku')
sgtitle(CM_text, 'Interpreter', 'latex', 'FontSize', 16)
exportgraphics(A, 'CM_14.png','Resolution', 300);


%% Sekcija 3. Filtriranje, frekvencijski domen za sum, potencijalno
% i za izdvajanje rasejanja na defektima (VF), ako ne, prostorne
% maske rade posao

Rm=0;
Rv=500;
filtar=bpdiskf(a,Rm,Rv);

% filtriranje niskih frekvencija

[Amp,Phase,I_filt]=fDFT2(I,a,filtar);

Razlika_org_filt=abs(double(I)-double(I_filt));
maxaca_raz=max(Razlika_org_filt,[],'all');
Razlika_org_filt=(1/maxaca_raz)*Razlika_org_filt;

figure;
subplot(2,2,1); imshow(I_filt,[]); title('Rekonstrukcija filtrirane FT')
subplot(2,2,2); imshow(log(1+Razlika_org_filt)*1); title('log(1+Razlika originalne i filtrirane slike)')
subplot(2,2,3); imshow(log(1+Amp),[]); title('Filtriran amplitudski spektar FT')
subplot(2,2,4); imshow(filtar); title('Primenjeni filtar')
sgtitle('LP filtriranje - Izdvajanje ivica, detekcija defekata na ogledalima, HQ', 'FontSize', 16)

%% Sekcija 4. Morfoloske operacije, popravka prekinutih linija


I=imread("C:\ETF\LULI - Julien Fuchs\Software\Neutrino\Slike_vezba\tir71_1WS.tif");
[m,n]=size(I);
I=I(220:m-250,100:n-150);
I_org=I;

a=2048;
Rm=0;
Rv=350;
filtar=bpdiskf(a,Rm,Rv);

[amp,phase,I_filt]=fDFT2(I,a,filtar);
Ieq=histeq(I);

I_org_bw=imbinarize(I,"adaptive");
Ieq_bw=imbinarize(Ieq,'adaptive');

se_line_3=[0 1 0;0 1 0;0 1 0];
se_line_5=[0 0 1 0 0;0 0 1 0 0;0 0 1 0 0;0 0 1 0 0;0 0 1 0 0];
se_line_7=[0 0 0 1 0 0 0;0 0 0 1 0 0 0;0 0 0 1 0 0 0;0 0 0 1 0 0 0;0 0 0 1 0 0 0;0 0 0 1 0 0 0;0 0 0 1 0 0 0];
se_line_9=[0 0 0 0 1 0 0 0 0;0 0 0 0 1 0 0 0 0;0 0 0 0 1 0 0 0 0;0 0 0 0 1 0 0 0 0;0 0 0 0 1 0 0 0 0;0 0 0 0 1 0 0 0 0;0 0 0 0 1 0 0 0 0;0 0 0 0 1 0 0 0 0;0 0 0 0 1 0 0 0 0];
se_line_11=[0 0 0 0 0 1 0 0 0 0 0;0 0 0 0 0 1 0 0 0 0 0;0 0 0 0 0 1 0 0 0 0 0;0 0 0 0 0 1 0 0 0 0 0;0 0 0 0 0 1 0 0 0 0 0;0 0 0 0 0 1 0 0 0 0 0;0 0 0 0 0 1 0 0 0 0 0;0 0 0 0 0 1 0 0 0 0 0;0 0 0 0 0 1 0 0 0 0 0;0 0 0 0 0 1 0 0 0 0 0;0 0 0 0 0 1 0 0 0 0 0];
se_line_13=[0 0 0 0 0 0 1 0 0 0 0 0 0;0 0 0 0 0 0 1 0 0 0 0 0 0;0 0 0 0 0 0 1 0 0 0 0 0 0;0 0 0 0 0 0 1 0 0 0 0 0 0;0 0 0 0 0 0 1 0 0 0 0 0 0;0 0 0 0 0 0 1 0 0 0 0 0 0;0 0 0 0 0 0 1 0 0 0 0 0 0;0 0 0 0 0 0 1 0 0 0 0 0 0;0 0 0 0 0 0 1 0 0 0 0 0 0;0 0 0 0 0 0 1 0 0 0 0 0 0;0 0 0 0 0 0 1 0 0 0 0 0 0;0 0 0 0 0 0 1 0 0 0 0 0 0;0 0 0 0 0 0 1 0 0 0 0 0 0];
I_org_bw_closed=imclose(I_org_bw,se_line_13);

Difference=abs(I_org_bw-I_org_bw_closed);
bjele=find(Difference==1);
diff_count=length(bjele);
tjekst_za_diff=sprintf('Razlika, pre i posle operacija zatvaranja, diffcount = %d',diff_count);
%% Prikaz

M=figure;
M.Position =[50, 0, 1300, 670];
subplot(2,2,1); imshow(I); title('Original')
subplot(2,2,2); imshow(Difference); title(tjekst_za_diff)
subplot(2,2,3); imshow(I_org_bw); title('Original, binarizovana')
subplot(2,2,4); imshow(I_org_bw_closed); title('Original, IMCLOSED')
sgtitle('Morfoloska popravka prekida pruga, StElem = 13x13 vertikalna linija', 'FontSize', 16)
exportgraphics(M, 'morf_13x13.png','Resolution', 300);










