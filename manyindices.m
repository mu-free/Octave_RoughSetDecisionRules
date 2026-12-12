% The plan is that we output a ?** x K matrix whose each row comprises a selection of indices
%
%         1 \leq i_1 \leq i_2 \leq . . . \leq i_K \leq N,
%
%  and that each possible such K-tuple shows up for one and only one row.
% It needs to work for all K from 2 up through N itself (when K=N there would be exactly one row, [1 2 . . . N]
%
% ?** DUH there are a total of N choose K such K-tuples of indices . . .  DUH!
%
function output=manyindices(N,K);

if K==2
nrows=N*(N-1)/2;
output=zeros(nrows,2);
counter=1;
for ii=1:N-1
for jj=ii+1:N
output(counter,:)=[ii jj];
counter++;
end
end
% Although it seems to work fine without this, it seems more efficient not to recurse this case all the way down
else if K==N
output=1:N;
%
else
starters=manyindices(N-1,K-1);
noldrows=size(starters,1);
outputchunks=cell(1,noldrows);
for ii=1:noldrows
MM=max(starters(ii,:));
outputchunks{ii}=zeros(N-MM,K);
counter=1;
for indx=(MM+1):N
outputchunks{ii}(counter,:)=[starters(ii,:),indx];
counter++;
end
end
nrowtot=0;
for ii=1:noldrows
nrowtot=nrowtot+size(outputchunks{ii},1);
end
output=zeros(nrowtot,K);
counter=1;
for ii=1:noldrows
chunknrows=size(outputchunks{ii},1);
output(counter:counter+chunknrows-1,:)=outputchunks{ii};
counter=counter+chunknrows;
end
end
end
%WOW! I wrote a recursive function that does something really useful, and successfully replaces
% the "arbitrary-depth nested for loop" problem we ran up against with the original reduct.m (now zreduct.m)
