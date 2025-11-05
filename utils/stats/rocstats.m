function [act,sup,pvalue,nsig,overlap_act,overlap_sup]=rocstats(aucrand,auc,options)
% inputs: aucrand = random shifted roc (beh,cell,shift), auc=original data
% auc (beh,cell), cutoff = cutoff to separate activated or suppressed (0.5 for auc, 0 for mean difference)
arguments
    aucrand
    auc
    options.cutoff = 0.5
end
nshift=size(aucrand,3);
[nb,nc]=size(auc);
pvalue = NaN(nb,nc);
for b=1:nb
    parfor c = 1:nc
        if sum(aucrand(b,c,:)>auc(b,c)) >= nshift/2
            pvalue(b,c)=2*sum(auc(b,c)>=aucrand(b,c,:))./nshift;
        elseif sum(aucrand(b,c,:)>auc(b,c)) < nshift/2
            pvalue(b,c)=2*sum(auc(b,c)<=aucrand(b,c,:))./nshift;
        end
    end
end
pvalue(pvalue==0)=2*0.1/nshift; % if p value = 0 assign the upper bound
nsig(:,1)=sum(pvalue<=0.05&auc>options.cutoff,2);
nsig(:,2)=sum(pvalue<=0.05&auc<options.cutoff,2);% first col activated cell, second col supressed cell  
% number of overlap 
act=(pvalue<=0.05&auc>options.cutoff);
sup=(pvalue<=0.05&auc<options.cutoff);
overlap_act=act*act';
overlap_sup=sup*sup';


