function [reg_new,idx] = sort_brain_reg(regs)
% sort brain regions according to depth 
seq = {'M2','ACC','PL','IL','CC','DS','LV','SFi','MS','LS','NAc','AC','BNST','LPO','MPOA','root'};
for i = 1:length(regs)
    if ~isempty(find(strcmp(regs(i),seq), 1))
        regid(i) = find(strcmp(regs(i),seq));
    else regid(i) = length(seq);
    end
end
[~,idx] = sort(regid,'ascend');
reg_new = regs(idx);