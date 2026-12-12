function [compareinds,R]=decisionReduct(X,da)
[m,n]=size(X);
% Obtain the rough upper and lower approximation of decision attribute value coimage partition cells
[va,lowersets,uppersets]=roughSets(X,da);
ndavals=length(va);
comparepairs=zeros(m,m);
% Rule for Decision Reduct - Compare each object in each lowerset to all objects outside of that lowerset
for vv=1:ndavals
for ii=find(lowersets(:,vv)==1)
comparepairs(ii,find(lowersets(:,vv)==0))=1;
end
end
compareinds=matFind(comparepairs,1);
R=reduct(X,compareinds)
end
