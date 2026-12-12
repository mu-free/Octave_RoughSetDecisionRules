% Input an information table _X_ 
%  with m objects/instances (rows) and n features (columns)
% Optional second input _compareinds_ will limit the rows of _M_ to just pairs i,j making up rows of _compareinds_
% Output the discernability matrix _D_ in the format of a m x m x n stacked matrix/3D array
% Optional second output unpacks the 3rd dim feature 'stacks' as rows of an m^2 x n matrix _M_

function [D,M]=discernMat(X,compareinds)

[m,n]=size(X);
D=zeros(m,m,n);

for ii=1:m
for jj=1:m
D(ii,jj,:)=X(ii,:)==X(jj,:);
end
end

D=~D;

% Put with each pairwise object comparison as an n-dim row (rows from 1:m^2) 
%  instead of as an n-dim stack vector entry in an m x m x n stacked matrix
% Use all distinct pairs if no comparison indices were specified
if ~exist('compareinds') || isempty(compareinds)
M=zeros(m*(m-1)/2,n);
counter=1;
for ii=2:m
for jj=1:ii-1
M(counter,:)=D(ii,jj,:);
counter++;
end
end
% If a list of object pairs to compare for discernability was provided, 
%  only take those specified D stacks to use as rows of M
else
nci=size(compareinds,1);
M=zeros(nci,n);
for kk=1:nci
M(kk,:)=D(compareinds(kk,1),compareinds(kk,2),:);
end
end
end
