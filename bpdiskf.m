function [PrstenFiltar] = bpdiskf(a,Rm,Rv)

% Band-Pass filtar (Prsten)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%           BF           %%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% unosi se a, filtar je kvadrat, duzina stranice = a

PrstenFiltar=zeros(a,a);        % <Rm ---> 0, <Rv ---> 1
r_manjeg_kruga=Rm;   % precnik malog kruga
r_veceg_kruga=Rv;    % precnik velikog kruga

% MESHGRID %
c_mid=floor(a/2);
r_mid=floor(a/2);

mreza_c=zeros(a,a);
mreza_r=zeros(a,a);
for j=1:a               % mreza gde kolone idu od -c_mid do +c_mid
    mreza_c(j,c_mid:a)=0:(a-c_mid);
    mreza_c(j,1:c_mid-1)=linspace(-c_mid+1,-1,c_mid-1);
end
for q=1:a
    mreza_r(r_mid:a,q)=-1:(a-r_mid-1);
    mreza_r(1:r_mid-1,q)=linspace(-r_mid,-2,r_mid-1);
end
% Kraj MESHGRID-a %

% pravljenje idealnog kruznog filtra
zabeleti=find(sqrt(mreza_r.^2+mreza_c.^2)<=r_veceg_kruga);
zacrneti=find(sqrt(mreza_r.^2+mreza_c.^2)<r_manjeg_kruga);
PrstenFiltar(zabeleti)=1;
PrstenFiltar(zacrneti)=0;
% figure;
% imshow(PrstenFiltar); title('Prstenasti band-pass filtar')

end