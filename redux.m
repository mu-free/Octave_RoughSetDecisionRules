% Input _X_ is a raw data table; 
% Optional second input _compareinds_ specifies a subset of pairs objects that will be compared for discernability
% Output is a matrix _R_ containing the reduct in the format 
%  01000000
%  00000001
%  10100000
%  00001010
%  00010100
%  ...
%  This example output would indicate there are 8 features in the data table and
%  either of feat2 or feat8 on its own is 'singly sufficient' to discern between all pairs of objects, and
%  any of the pairs {feat1,feat3}, {feat5,feat7}, {feat4,feat6} 
%   are jointly/'doubly sufficient' to discern between all pairs of objects, etc
% Optional second output _M_ is the 2d matrix format of the discernability matrix for the pairs of objects compared
%  as specified by the input _compareinds_
%
function [R,M]=redux(X,compareinds)

if ~exist('compareinds')
compareinds=[];
end

[nobj,nfeat]=size(X);
[D,M]=discernMat(X,compareinds);
%Lets try storing the Reduct Disjuncts in separate matrices in a cell, according to the number of conjuncted features
RDs=cell(1,nfeat);
%Store the number of singly sufficient features, number of doubly sufficient features, ... in a vector for convenience
nksfeats=zeros(1,nfeat);

%Do this double-ing in case there is only one discerning feature row in M,
%  because otherwise the min() used below to extract singly sufficient features would not act
%  columnwise (since there'd be only one row); it would give the scalar min of the single D row.
%  Took a little while to figure that one out!
if size(M,1)==1
M=[M;M];
end

%Extract all singly sufficient features
ssmat=[];
ss=min(M);
ssinds=find(ss==1);
for ii=ssinds
newvec=zeros(1,nfeat);
newvec(ii)=1;
ssmat=[ssmat;newvec];
end
RDs{1}=ssmat;
nksfeats(1)=length(ssinds);

%Remove singly sufficient features from future checks, 
%  since they can't be part of any larger reduct conjunctions.
%  _nnssfeats_ is the (integer) number of non-singly-sufficient features.
%  _nssinds_ is the (row of) non-singly-sufficient feature indices.
nssinds=find(ss==0);
nnssfeats=length(nssinds);


%Extract doubly sufficient features, leaving this one 'by hand for now' but should probably move into the K loop
dsmat=[];
for ii=1:nnssfeats-1
for jj=ii+1:nnssfeats
oa=nssinds(ii);
ob=nssinds(jj);
sufficient=min((max((M(:,[oa,ob]))'))');
if sufficient==1
newvec=zeros(1,nfeat);
newvec([oa,ob])=1;
dsmat=[dsmat;newvec];
end
end
end
ndsfeats=size(dsmat,1);
RDs{2}=dsmat;
nksfeats(2)=ndsfeats;

%Proceed to extract all minimal K-tuply sufficient K-tuples,
% i.e. search for any minimal K-tuple conjunctions in the disjunctive normal form of the discernability function
% for the remaining possible values of K
for K=3:nfeat
if nnssfeats<K
break
end
kfeatinds=manyindices(nnssfeats,K);
nck=size(kfeatinds,1);
newmat=zeros(nck,nfeat);
counter=1;
for ii=1:nck
%Make a row of feature indices _checkfeats_ and a 0/1 feature vector _newvec_ to represent the chosen K-tuple of features
newvec=zeros(1,nfeat);
checkfeats=nssinds(kfeatinds(ii,:));
newvec(checkfeats)=1;
%Check if the new K-tuple contains any smaller rr-tuply sufficient rr-tuples
breakcheck=0;
for rr=2:K-1
if breakcheck==0 && nksfeats(rr)>0
for tt=1:nksfeats(rr)
if min((RDs{rr}(tt,:).*newvec)==RDs{rr}(tt,:))==1
breakcheck=1;
break
end
end
end
end
%Would be better to figure out how to do a double-break, that would break out of 2 for loops, 
% so we wouldn't have to wait to the very end of the rr for loop, i.e. don't have to  keep checking all the larger rr-tuples 
% if we've already identified an rr-tuply sufficient rr-tuple contained in the current K-tuple
if breakcheck==1
break
end
%Provided the K-tuple isn't redundant, check now whether it is sufficient to discern between all requested objects
sufficient=min((max((M(:,checkfeats))'))');
if sufficient==1
newmat(counter,:)=newvec;
counter++;
end
end
nnewrows=sum(max(newmat')>0);
RDs{K}=newmat(1:nnewrows,:);
nksfeats(K)=nnewrows;
end
%Merge the cell entries for general-purpose output and for use in decision.m in particular
R=zeros(sum(nksfeats),nfeat);
if nksfeats(1)>0
R(1:nksfeats(1),:)=RDs{1};
end
for jj=2:nfeat
if nksfeats(jj)>0
R((sum(nksfeats(1:(jj-1)))+1):sum(nksfeats(1:jj)),:)=RDs{jj};
end
end
%FunctionEnd
end
