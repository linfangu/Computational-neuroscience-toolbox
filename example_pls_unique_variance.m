%% pls regress x/y location of 2 animals - unique variance encoding of other 
clear
datapath = 'D:\Linfan\cooperation\miniscope_new\E_compiled_17_pairs.mat';
save_path = 'D:\Linfan\cooperation\miniscope_new\pls';
pair_ids = {1:5,6:10,11:17};
dvar = nan(17,2,3); % pair x animal x self/partner/both
dvaropaque = nan(17,2,3); % pair x animal x self/partner/both
varexp = nan(17,2,2); % total varexplained pair x animal x condition
for i = 2:3
[dvar(pair_ids{i},:,:),dvaropaque(pair_ids{i},:,:),varexp(pair_ids{i},:,:)] = total_and_unique_var(datapath,save_path,pair_ids{i});
end
%% unique variance of self and partner location in mesh and opaque conditions
figure
data = {reshape(dvar(:,:,1),[],1),reshape(dvaropaque(:,:,1),[],1);reshape(dvar(:,:,2),[],1),reshape(dvaropaque(:,:,2),[],1)}; % Condition x group
barError(data,'conditions',{'Self Unique Var','Partner Unique Var'},'groups',{'Mesh','Opaque'})
ylabel('varexp')
%% percentage of unique variance in total variance 
figure; subplot(1,2,1)
%dvar(any(dvar<0,3),:) = nan;
p_self = reshape(dvar(:,:,1)./dvar(:,:,3),[],1);
p_partner = reshape(dvar(:,:,2)./dvar(:,:,3),[],1);
p_shared = reshape((dvar(:,:,3) -dvar(:,:,1) - dvar(:,:,2))./dvar(:,:,3),[],1) ;
venn([nanmean(p_self)+nanmean(p_shared),nanmean(p_partner)+nanmean(p_shared)],nanmean(p_shared))
subplot(1,2,2)
%dvaropaque(any(dvaropaque<0,3),:) = nan;
p_self = reshape(dvaropaque(:,:,1)./dvaropaque(:,:,3),[],1);
p_partner = reshape(dvaropaque(:,:,2)./dvaropaque(:,:,3),[],1);
p_shared = reshape((dvaropaque(:,:,3) -dvaropaque(:,:,1) - dvaropaque(:,:,2))./dvaropaque(:,:,3),[],1) ;
venn([nanmean(p_self)+nanmean(p_shared),nanmean(p_partner)+nanmean(p_shared)],nanmean(p_shared))

%%
function [dvar,dvaropaque,varexp] = total_and_unique_var(datapath,save_path,pair_ids)
load(datapath,'E')
E = E(pair_ids);
%unique var compare to shuffle (shuffle target var)
random_group = {[1,2],[3,4],[1,2,3,4]};
var_name = {'shuffle-self','shuffle-other','shuffle-all'};
nshift = 100;
dvar = nan(length(E),2,3); % pair x animal x self/partner/both
dvaropaque = nan(length(E),2,3); % pair x animal x self/partner/both
varexp = nan(length(E),2,2); % total varexplained pair x animal x condition
for p = 1:length(E)
    for s = 1:2
        idx = E{p}{1}.session(:,s);
        xy{1} = squeeze(E{p}{1}.tracks(idx,5,:,1)); % use body location 
        xy{2} = squeeze(E{p}{1}.tracks(idx,5,:,2));
        for a = 1:2
            x = [xy{a},xy{a}-xy{setdiff(1:2,a)}];
            y = zscore(E{p}{a}.FiltTraces(idx,:));
            % run plsr y
            [XL,YL,XS,YS,BETA,PCTVAR,MSE,stats] = plsregress(x,y);
            varexp(p,a,s) = sum(PCTVAR(2,:));

            shift = randi([10,length(y)-10],1,nshift);
            for r = 1:length(random_group)
                parfor sh = 1:nshift % shuffle behavior
                    shuffled = circshift(x(:,random_group{r}),shift(sh),1);
                    newX = [x(:,setdiff(1:size(x,2),random_group{r})),shuffled];
                    [XL,YL,XS,YS,BETA,PCTVAR,MSE,stats] = plsregress(newX,y);
                    varshuf(sh,r) = sum(PCTVAR(2,:));
                end
            end
            if s == 1
                dvar(p,a,:) = varexp(p,a,s)-mean(varshuf,1);
            else
                dvaropaque(p,a,:) = varexp(p,a,s)-mean(varshuf,1);
            end
        end
    end
end

% set(f,'PaperPosition',[0 0 10 25])
% print(f,'-dpng','-r200',[save_path,'\unique_variance.png'])
save([save_path,'\unique_var_',num2str(pair_ids(1)),'_',num2str(pair_ids(end)),'.mat'],'dvar','dvaropaque','varexp')
end