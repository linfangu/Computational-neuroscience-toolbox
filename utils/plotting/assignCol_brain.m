
function colors = assignCol_brain(regNames)

%regs = {'M2','ACC','PL','IL','CC','DS','LV','SFi','MS','LS','NAc','AC','BNST','LPO','MPOA','root'};
%regs = ["CA1","CA3","DG-mo","DG-po","DG-sg","LP","PO","SSp-tr4","SSp-tr5","SSp-tr6a","SSp-tr6b","VPLpc","alv","ccb","cing"];
regs = ["Habenula"	"PFC"	"HPC"	"Hypothalamus"	"Septum"	"Primary Motor Cortex"	"Secondary Motor Ctx"	"Thalamus"	"Striatum"	"Midbrain"	"Somatosensory"	"Visual"	"fiber tracts"	"Ventricles"];
% colorList =       {[0.57,0.13,0.40],... % M2
%     [0.70 0.14 0.24],... % PL
%     [0.89 0.28 0.09],... % ACC
%     [0.94 0.68 0.18],... % cc
%     [0.9 0.95 0.31],... % ventricle
%     [0.7 0.95 0.45],... % lat. septum
%     [0.51 0.89 0.77],... % NAc
%     [0.29 0.67 0.83],... % LPO
%     [0.09 0.15 0.75],... % MPOA
%     [0.8 0.8 0.8]}; % root

cl = turbo(171);
colorList = mat2cell(cl(161:-10:10,:),ones(1,16),3);

%% PFC use ACC color, POA use MPOA color 
%regs{end+1} = 'PFC'; colorList{end+1} = colorList{2};
%regs{end+1} = 'POA'; colorList{end+1} = colorList{15};

if iscell(regNames)
    for c = 1:numel(regNames)
        if any(strcmp(regs,regNames{c}))
            colors{c} = colorList{strcmp(regs,regNames{c})};
        else
            colors{c} = [0.8 0.8 0.8];
        end
    end
elseif isstring(regNames)
    for c = 1:numel(regNames)
        if any(strcmp(regs,regNames(c)))
            colors{c} = colorList{strcmp(regs,regNames(c))};
        else
            colors{c} = [0.8 0.8 0.8];
        end
    end
end

end










