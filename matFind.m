function output=matFind(input,value)
[m,n]=size(input);
indices=find(input==value);
rem=mod(indices,m);
rem(find(rem==0))=m;
column=(indices-rem)./m+1;
output=[rem,column];
end
