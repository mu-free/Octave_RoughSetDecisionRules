%This function will call on roughSets.m and then redux.m, which in turn calls on discernMat.m and manyindices.m
%
function rules=decision(X,da)
[m,n]=size(X);
% Obtain the rough upper and lower approximation the cells of the partition of objects by decision attribute values
[va,lowersets,uppersets]=roughSets(X,da);
ndavals=length(va);
% Rule for Decision Reduct - for each object in a lowerset, compute a reduct from its row(or column) of the 
%  discernability matrix, excluding the comparisons with other objects in the same lowerset
%  Each disjunct of the reduct will provide one rule for concluding the decision attribute value of the given object
rules=-128*ones(2^n*sum(sum(lowersets)),n);
counter=1;
for vv=1:ndavals
compareobjs=find(lowersets(:,vv)==0);
ncompareobjs=length(compareobjs);
%NOTE - apparently the output of find is a column vector of indices (since we were finding good entries on a column vector)
%  but to be used to index a for loop index we have to transpose it to a row vector!  The more you know . . .
for ii=(find(lowersets(:,vv)==1))'
compareinds=[ii*ones(ncompareobjs,1),compareobjs];
R=redux(X,compareinds);
goodrows=find(R(:,da)==0);
R=R(goodrows,:);
nred=size(R,1);
for rr=1:nred
%NOTE - here because we are finding good entries in a row, the output of find is a row
ruleindxs=[find(R(rr,:)==1),da];
rulevals=X(ii,ruleindxs);
rules(counter,ruleindxs)=rulevals;
counter++;
end
end
end
rules=unique(rules,"rows");
end
