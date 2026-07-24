function [I] = autoCrop(I,koef_secenja)
% Funkcija za ulaz uzima sliku i tezinski koeficijent koriscen
% za uslov odbacivanja, koef_secenja se mnozi sa globalnim prosecnim
% intezitetom osvetljenosti piksela, i sve kolone i redove ciji je 
% prosek ispod skaliranog globalnog proseka odbacuje
[m,n]=size(I);

avg_global=mean(I,'all');
avg_rows=mean(I,2);
avg_columns=mean(I);

seci_od_gore=0;
seci_od_dole=0;
seci_od_ljevo=0;
seci_od_desno=0;

   % koef_secenja => koeficijent skaliranja prosecne osvetljenosti
   % za uslov izbacivanja redova/kolona

uslov=1; % jos nije nadjen svetliji od globalnog proseka
ii=1;
while uslov==1 && ii<=m % izbacivanje mracnih redova sa gornje strane
    if avg_rows(ii)<avg_global*koef_secenja
        ii=ii+1;
    else
        uslov=0;
        seci_od_gore=ii;
    end
end
jj=1;
uslov=1;
while uslov==1 && jj<=n % izbacivanje mracnih kolona sa leve strane
    if avg_columns(jj)<avg_global*koef_secenja
        jj=jj+1;
    else
        uslov=0;
        seci_od_ljevo=jj;
    end
end
uslov=1;
ii=m;
while uslov==1 && ii>=1 % izbacivanje mracnih redova sa donje strane
    if avg_rows(ii)<avg_global*koef_secenja
        ii=ii-1;
    else
        uslov=0;
        seci_od_dole=m-ii;
    end
end
jj=n;
uslov=1;
while uslov==1 && jj>=1 % izbacivanje mracnih kolona sa desne strane
    if avg_columns(jj)<avg_global*koef_secenja
        jj=jj-1;
    else
        uslov=0;
        seci_od_desno=n-jj;
    end
end

I=I(seci_od_gore:(m-seci_od_dole),seci_od_ljevo:(n-seci_od_desno));

end