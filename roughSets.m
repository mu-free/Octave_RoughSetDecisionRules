% Input X is a raw information table, da is the index of the decision attribute
% Output consists of a row _davals_ containing the range of values of the chosen decision attribute
%  and two m x ndavals matrices _lowersets_ and _uppersets_ 
%  whose each column corresponding to a given daval indicate with 0/1s which objects belong to the
%  lower and upper rough approximation of the decision attribute coimages {objects:da==daval}
%
function [davals,lowersets,uppersets]=roughSets(X,da)

[m,n]=size(X);
nondainds=find((1:n)~=da);
sortedcol=sort(X(:,da));
newvalspots=sortedcol(2:m)~=sortedcol(1:m-1);
ndavals=sum(newvalspots)+1;
davals=[sortedcol(1);sortedcol(find(newvalspots==1)+1)]';

uppersets=zeros(m,ndavals);
lowersets=zeros(m,ndavals);
dacoimages=cell(1,ndavals);
for vv=1:ndavals
dacoimages{vv}=find(X(:,da)==davals(vv));
lowersets(dacoimages{vv},vv)=1;
uppersets(dacoimages{vv},vv)=1;
end

for vv=1:ndavals-1
for ii=1:length(dacoimages{vv})
for uu=(vv+1):ndavals
for jj=1:length(dacoimages{uu})
oiv=dacoimages{vv}(ii);
oju=dacoimages{uu}(jj);
if X(oiv,nondainds)==X(oju,nondainds)
uppersets([oiv,oju],[vv,uu])=1;
lowersets(oiv,vv)=0;
lowersets(oju,uu)=0;
end
end
end
end
end

end
