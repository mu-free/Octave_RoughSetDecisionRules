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

function [R,M]=zreduct(X,compareinds)

if ~exist('compareinds')
compareinds=[];
end

[nobj,nfeat]=size(X);
[D,M]=discernMat(X,compareinds);

%Do this because otherwise the min() used just below to extract singly sufficient features will not do
%  columnwise (since there'd be only one row), it will give the scalar min of the single D row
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

%Remove singly sufficient features from future checks, since they can't be part of
%  any larger reduct conjunctions
nssinds=find(ss==0);
nnssfeats=length(nssinds);
%NOTE nnnssfeats is number of non-singly-sufficient features


%Extract doubly sufficient features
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

%Extract triply sufficient features
if nnssfeats<3
R=[ssmat;dsmat];
return
end
tsmat=[];
for ii=1:nnssfeats-2
for jj=ii+1:nnssfeats-1
for kk=jj+1:nnssfeats
oa=nssinds(ii);
ob=nssinds(jj);
oc=nssinds(kk);
newvec=zeros(1,nfeat);
newvec([oa,ob,oc])=1;
%Here we're going to disqualify the triple of features if they include any doubly sufficient pair of features
breakcheck=0;
if ndsfeats>0
for ll=1:ndsfeats
if min(dsmat(ll,:).*newvec==dsmat(ll,:))==1
breakcheck=1;
end
end
if breakcheck==1
break
end
end
%Provided oa,ob,oc doesn't include a doubly sufficient pair, we check for its triple-sufficiency
sufficient=min((max((M(:,[oa,ob,oc]))'))');
if sufficient==1
tsmat=[tsmat;newvec];
end
end
end
end
ntsfeats=size(tsmat,1);

%Extract quadruply sufficient features
if nnssfeats<4 
R=[ssmat;dsmat;tsmat];
return
end
qsmat=[];
for ii=1:nnssfeats-3
for jj=ii+1:nnssfeats-2
for kk=jj+1:nnssfeats-1
for ll=kk+1:nnssfeats
%Construct each quadruple combination of features
checkfeats=nssinds([ii,jj,kk,ll]);
newvec=zeros(1,nfeat);
newvec(checkfeats)=1;
%Skip any that contain doubly sufficient pairs 
breakcheck=0;
if ndsfeats>0
for dd=1:ndsfeats
if min(dsmat(dd,:).*newvec==dsmat(dd,:))==1
breakcheck=1;
end
end
if breakcheck==1
break
end
end
%Skip any that contain triply sufficient triples
if ntsfeats>0
for tt=1:ntsfeats
if min(tsmat(tt,:).*newvec==tsmat(tt,:))==1
breakcheck=1;
end
end
if breakcheck==1
break
end
end
%Provided now it isn't redundant, check whether the current quadruple is sufficient to discern
sufficient=min((max((M(:,checkfeats))'))');
if sufficient==1
qsmat=[qsmat;newvec];
end
end
end
end
end
nqsfeats=size(qsmat,1);

if nnssfeats<5
R=[ssmat;dsmat;tsmat;qsmat];
return
end
psmat=[];
for ii=1:nnssfeats-4
for jj=ii+1:nnssfeats-3
for kk=jj+1:nnssfeats-2
for ll=kk+1:nnssfeats-1
for mm=ll+1:nnssfeats
newvec=zeros(1,nfeat);
checkfeats=nssinds([ii,jj,kk,ll,mm]);
newvec(checkfeats)=1;
%Checking for whether the 5-tuple would really be minimal
breakcheck=0;
%check for doubles
if ndsfeats>0
for dd=1:ndsfeats
if min(dsmat(dd,:).*newvec==dsmat(dd,:))==1
breakcheck=1;
end
end
if breakcheck==1
break
end
end
%check for triples
if ntsfeats>0
for tt=1:ntsfeats
if min(tsmat(tt,:).*newvec==tsmat(tt,:))==1
breakcheck=1;
end
end
if breakcheck==1
break
end
end
%check for quadruples
if nqsfeats>0
for qq=1:nqsfeats
if min(qsmat(qq,:).*newvec==qsmat(qq,:))==1
breakcheck=1;
end
end
if breakcheck==1
break
end
end
%Provided it isn't redundant, check whether the quintuple is sufficient to discern
sufficient=min((max((M(:,checkfeats))'))');
if sufficient==1
psmat=[psmat;newvec];
end
%end the for loops
end
end
end
end
end
npsfeats=size(psmat,1);

%Find minimal sixtuples that are sufficient to discern between all pairs of objects
if nnssfeats<6
R=[ssmat;dsmat;tsmat;qsmat;psmat];
return
end
hsmat=[];
for ii=1:nnssfeats-5
for jj=ii:nnssfeats-4
for kk=jj:nnssfeats-3
for ll=kk:nnssfeats-2
for mm=ll:nnssfeats-1
for nn=mm:nnssfeats
newvec=zeros(1,nfeats);
checkfeats=nssinds([ii jj kk ll mm nn]);
newvec(checkfeats)=1;
%Checking for whether the 6-tuple would really be minimal
breakcheck=0;
%check for doubles
if ndsfeats>0
for dd=1:ndsfeats
if min(dsmat(dd,:).*newvec==dsmat(dd,:))==1
breakcheck=1;
end
end
if breakcheck==1
break
end
end
%check for triples
if ntsfeats>0
for tt=1:ntsfeats
if min(tsmat(tt,:).*newvec==tsmat(tt,:))==1
breakcheck=1;
end
end
if breakcheck==1
break
end
end
%check for quadruples
if nqsfeats>0
for qq=1:nqsfeats
if min(qsmat(qq,:).*newvec==qsmat(qq,:))==1
breakcheck=1;
end
end
if breakcheck==1
break
end
end
%check for quintuples
if npsfeats>0
for pp=1:npsfeats
if min(psmat(pp,:).*newvec==psmat(pp,:))==1
breakcheck=1;
end
end
if breakcheck==1
break
end
end
%Now that we know it would be minimal, check if the sixtuple sufficiently discerns and add to the reduct if so
sufficient=min((max((M(:,checkfeats))'))');
if sufficient==1
hsmat=[hsmat;newvec];
end
%end the for loops
end
end
end
end
end
end

%Combine the output
R=[ssmat;dsmat;tsmat;qsmat;psmat;hsmat];
end
