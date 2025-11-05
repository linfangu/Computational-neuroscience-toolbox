%% first sniffing for each presentation
clear 
data_id = {'MA2b','MA5b','MA7a','MA8a','MA10a'};
sortby = 'region';
%sortby = 'all';
for a = 1:length(data_id)
    p='D:\Linfan\NeuroPixels\Data';
    load([p,'\',data_id{a},'.mat']);
    animal_id = NP.animalID;
    save_path=['D:\Linfan\NeuroPixels\MFOP_all_animals\',animal_id,'\analysis-results\peth\by',sortby];
    mkdir(save_path)
    targetlist={'male','female','pup','object'};
    resamp_rate=20;
    social_list=[7,8,9]; % any kind of sniffing
    obj_list=[13]; % exp_obj
    % social_list=[3,7,8,9]; % any kind of sniffing + approach
    % obj_list=[3,13]; % exp_obj and approach
    ras=compressMatrix(NP.raster,1,100/resamp_rate);
    ras=zscore(ras,[],2);
    ras=halfgaussFilter(ras,0.5*resamp_rate);
    bv=compressMatrix(NP.behaviors.bvMat,1,100/resamp_rate);bv=(bv>0.5);
    tar=compressMatrix(NP.behaviors.targetMat,1,100/resamp_rate);tar=(tar>0.5);
    time_wd = [-5 5]; % two seconds before and after onset (defaut)
    subtract_wd = [-5 -1];
    if strcmp(sortby,'all')
        %% set order based on all
        % male female pup
        for t_idx=1:3
            [A{t_idx},ind{t_idx},time_mat{t_idx},nbout(t_idx)]=first_beh_in_sessions(tar,ras,bv,t_idx,social_list,"time_wd",time_wd,'subtract_wd',subtract_wd);
        end
        %object
        t_idx=4;
        [A{t_idx},ind{t_idx},time_mat{t_idx},nbout(t_idx)]=first_beh_in_sessions(tar,ras,bv,t_idx,obj_list,"time_wd",time_wd,'subtract_wd',subtract_wd);
    elseif strcmp(sortby,'region')
        %% alternatively - set order based on each brain region
        ind=[];
        for t_idx=1:4 % presentation
            ind{t_idx}=[];
            for r=1:length(NP.regs)
                r_idx=find(NP.clu_reg==r);
                if t_idx<=3
                    [a,order,time_mat{t_idx},nbout(t_idx)]=first_beh_in_sessions(tar,ras(r_idx,:),bv,t_idx,social_list,'plot',0,"time_wd",time_wd,'subtract_wd',subtract_wd);
                else
                    [a,order,time_mat{t_idx},nbout(t_idx)]=first_beh_in_sessions(tar,ras(r_idx,:),bv,t_idx,obj_list,'plot',0,"time_wd",time_wd,'subtract_wd',subtract_wd);
                end
                ind{t_idx}=[ind{t_idx},r_idx(order)];
                A{t_idx}(r_idx,:)=a; % concatenate different regions
            end
        end
    end
    %% same ordering applied to different targets

    idx=[7,8,9,13,3,10,19,23]; % behaviors to plot on the top
    [colors,~] = assignColors(NP.behaviors.bvNames);
    PETH_by_order(A,ind,targetlist,'time_wd',time_wd,'clim',[-1,2],'trace_rank',ind,'nbouts',nbout,'colors',colors(idx),'bvmat',bv(idx,:),'timematrix',time_mat,'output_path',save_path,'unit',[NP.depth,NP.cls_lab],'regs',NP.clu_reg,'regname',NP.regs)
    % PETH_by_order(A,ind,targetlist,'clim',[-1,2],'trace_rank',ind,'nbouts',repelem(7,length(A),1),'colors',colors(idx),'bvmat',bv(idx,:),'timematrix',time_mat,'unit',[NP.depth,NP.cls_lab],'regs',NP.clu_reg,'regname',NP.regs)









    %
    % %% without z-score - change everything into log scale
    % clear
    % p='D:\Linfan\NeuroPixels\Data';
    % load([p,'\MA5b.mat']);
    % resamp_rate=20;
    % social_list=[7,8,9]; % any kind of sniffing
    % obj_list=[13];
    % ras=compressMatrix(NP.raster,1,100/resamp_rate);
    % ras=halfgaussFilter(ras,0.5*resamp_rate);
    % bv=compressMatrix(NP.behaviors.bvMat,1,100/resamp_rate);bv=(bv>0.5);
    % tar=compressMatrix(NP.behaviors.targetMat,1,100/resamp_rate);tar=(tar>0.5);
    % %% extract before and after sniffing - order overall
    % time_wd = [-2 2]; % two seconds before and after (defaut)
    % for t_idx=1:3
    % [A{t_idx},ind{t_idx},onsets{t_idx}]=first_beh_in_sessions(tar,ras,bv,t_idx,social_list,"subtract",0,'plot',0);
    % end
    % [A{4},ind{4},onsets{4}]=first_beh_in_sessions(tar,ras,bv,4,obj_list,"subtract",0,'plot',0); % object
    % %% set order based on each brain region
    % ind_reg=[];
    % for t_idx=1:4 % presentation
    %     ind_reg{t_idx}=[];
    %     for r=1:length(NP.regs)
    %         r_idx=find(NP.clu_reg==r);
    %         if t_idx<=3
    %             [a,order,onsets{t_idx}]=first_beh_in_sessions(tar,ras(r_idx,:),bv,t_idx,social_list,'plot',0,"subtract",0);
    %         else
    %             [a,order,onsets{t_idx}]=first_beh_in_sessions(tar,ras(r_idx,:),bv,t_idx,obj_list,'plot',0,"subtract",0);
    %         end
    %         ind_reg{t_idx}=[ind_reg{t_idx},r_idx(order)];
    %         A{t_idx}(r_idx,:)=a; % concatenate different regions
    %     end
    % end
    % %% same ordering applied to different targets
    % %save_path='D:\Linfan\NeuroPixels\NP5\analysis-results\peth\by_reg';
    % save_path='D:\Linfan\NeuroPixels\NP5\analysis-results\peth\by_reg\not_zscored';
    % targetlist={'male','female','pup','object'};
    % idx=[7,8,9,13,3,10,19,23];
    % [colors,~] = assignColors(NP.behaviors.bvNames);
    % PETH_by_order(A,ind_reg,targetlist,'log',1,'trace_rank',ind,'nbouts',repelem(7,length(A),1),'colors',colors(idx),'bvmat',bv(idx,:),'onsets',onsets,'output_path',save_path,'unit',[NP.depth,NP.cls_lab],'regs',NP.clu_reg,'regname',NP.regs)
    % % PETH_by_order(A,ind,targetlist,'clim',[-1,2],'trace_rank',ind,'nbouts',repelem(7,length(A),1),'colors',colors(idx),'bvmat',bv(idx,:),'onsets',onsets,'output_path',save_path,'unit',[NP.depth,NP.cls_lab],'regs',NP.clu_reg,'regname',NP.regs)
end