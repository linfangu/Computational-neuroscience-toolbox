function PETH_by_order(A,orders,behavName,options)
% inputs: A - cell array mean activity of bouts for each behavior/target
% neuron x time
% orders - cell array (order sorted based on each behavior/target)
% behavName - cell array (name of the behavior/target)
arguments
    A
    orders
    behavName
    options.plottrace logical = true
    options.bvmat =[] % bv matrix used for behavioural composition during the period
    options.colors % bv colors used for behavioural composition during the period
    options.timematrix = cell(1,10) % cell array of time taken
    options.onsets = cell(1,10) % onsets of each bout
    options.time_wd = [-2 2]
    options.sample_rate= 20
    options.output_path = [] % only save the figure if path is given
    options.figname = [] % cell, name of each figure without .png
    options.addname = []
    options.nbouts = [] % number of bouts for each behavior
    options.unit=[]; % first col depth, second col group label
    options.regs=[];% region index
    options.regname=[];% region names
    options.trace_rank = []; % the rank index used in the summary plots under heatmap, if different
    options.clim = [];
    options.log logical = 0 % whether heatplot colors is in log range
end
nc = size(A{1}, 1);
pre=options.time_wd(1);post=options.time_wd(2);resamp_rate=options.sample_rate;
if isempty(options.trace_rank)
    options.trace_rank=orders;
end
for k = 1:length(orders) % sort by
    %outFig = figure('visible', 'off');
    outFig = figure;
    set(outFig, 'PaperPosition', [0 0 20 12]);
    clf
    if ~isempty(options.unit) % plot unit depth and unit group
        p=subplot_calculator(11,4*length(A)+2,2:5,4*length(A)+1);
        subplot(11,4*length(A)+2,p)
        y=[length(options.unit):-1:1]'; % because heatmap plot from top and quiver from bottom
        u=max(options.unit(:,1))-options.unit(orders{k},1);
        for i=1:2 % 1 is MUA, 2 is good unit
            y0=y(options.unit(orders{k},2)==i);
            u0=u(options.unit(orders{k},2)==i);
            quiver(0*y0,y0,u0,0*u0,'ShowArrowHead' ,'off','LineWidth',0.75);hold on
        end
        hold off
        xlabel('Depth from top');xticks([]);yticks([]);ylim([0.5 nc+0.5])
    end
    if ~isempty(options.regs) % plot regions
        p=subplot_calculator(11,4*length(A)+2,2:5,4*length(A)+2);
        subplot(11,4*length(A)+2,p)
        y=[nc:-1:1]';
        regcol=assignCol_brain(options.regname);
        hold on
        for i=1:length(y)
            line([0 1],[y(i) y(i)],'Color',regcol{options.regs(orders{k}(i))},'LineWidth',0.75)
        end
        xlabel('region');xticks([]);yticks([]);ylim([0.5 nc+0.5]);
        p=subplot_calculator(11,4*length(A)+2,6:7,4*length(A)+2);
        subplot(11,4*length(A)+2,p)
        behavior_legend(options.regname,regcol) % brain area legend
    end
    for j=1:length(A) % plot heatmap
        if ~isempty(options.bvmat) % behavior composition
            p=subplot_calculator(11,4*length(A)+2,1,[1:4]+4*(j-1));
            subplot(11,4*length(A)+2,p)
            bv_composition(options.colors,options.bvmat,options.timematrix{j},-pre,post,resamp_rate,'onsets',options.onsets{j});axis off
        end
        p=subplot_calculator(11,4*length(A)+2,2:5,[1:4]+4*(j-1));
        hl=subplot(11,4*length(A)+2,p); % main activity heatplot
        %         if options.log
        %             dat=A{j}(orders{k},:);
        %             imagesc(pre:1/resamp_rate:post,1:nc,((dat>0).*log(dat))+(-(dat<0).*log(-dat)))
        %         else
        %             imagesc(pre:1/resamp_rate:post,1:nc,A{j}(orders{k},:))
        %         end
        A{j}(isnan(A{j})) = 0;
        imagesc(pre:1/resamp_rate:post,1:nc,A{j}(orders{k},:))
        if options.log
            set(gca,'ColorScale','log')
        end
        xticks(pre:1:post);xticklabels([]);
        ax2=gca;if ~isempty(options.clim); ax2.CLim=options.clim;end
        if ~options.log
            colormap(bluewhitered('axis',hl));
        end
        colorbar('west');
        if j~=1;yticklabels({});end
        if ~isempty(options.nbouts)
            textTitle = [behavName{j},'(n=',num2str(options.nbouts(j)),')'];
        else; textTitle = behavName{j};
        end
        if k == j
            title(textTitle, 'color', 'r')
        else
            title(textTitle, 'color', 'k')
        end
        p=subplot_calculator(11,4*length(A)+2,6:7,[1:4]+4*(j-1));
        if options.plottrace
            subplot(11,4*length(A)+2,p) % average traces
            [~,p1(j)] = plotEvent(pre:1/resamp_rate:post,mean(A{j},1),'all cells',pre,post);xticks(-2:0.5:2);xticklabels([]);
            topQuarter = round(nc/4);
            cell_up = options.trace_rank{k}(1:topQuarter);
            cell_dn = options.trace_rank{k}(end-topQuarter+1:end);
            if nnz(cell_up) > 0
                p=subplot_calculator(11,4*length(A)+2,8:9,[1:4]+4*(j-1));
                subplot(11,4*length(A)+2,p)
                [~,p2(j)] = plotEvent(pre:1/resamp_rate:post,mean(A{j}(cell_up,:), 1), ['Top ', num2str(nnz(cell_up)) ' activated'],pre,post);
                xticks(pre:1:post);xticklabels({});
            end
            if nnz(cell_dn) > 0
                p=subplot_calculator(11,4*length(A)+2,10:11,[1:4]+4*(j-1));
                subplot(11,4*length(A)+2,p)
                [~,p3(j)] = plotEvent(pre:1/resamp_rate:post,mean(A{j}(cell_dn,:), 1), ['Top ', num2str(nnz(cell_dn)) ' suppressed'],pre,post);
                xlabel('time(s)')
            end
        end
    end
    linkaxes(p1,'y')
    linkaxes(p2,'y')
    linkaxes(p3,'y')
    if ~isempty(options.regs)&&options.plottrace % plot pie chart of top quarter units' region
        p=subplot_calculator(11,4*length(A)+2,8:9,4*length(A)+[1,2]);
        subplot(11,4*length(A)+2,p)
        [gc,grps]=groupcounts(options.regs(cell_up)');
        hPieComponentHandles=pie(gc);
        ax = get(gca);
        delete(findobj(ax.Children,'type','text'));
        SetPieChartColors(hPieComponentHandles, vertcat(regcol{grps}));
        p=subplot_calculator(11,4*length(A)+2,10:11,4*length(A)+[1,2]);
        subplot(11,4*length(A)+2,p)
        [gc,grps]=groupcounts(options.regs(cell_dn)');
        hPieComponentHandles=pie(gc);
        ax = get(gca);
        delete(findobj(ax.Children,'type','text'));
        SetPieChartColors(hPieComponentHandles, vertcat(regcol{grps}));
    end
    if ~isempty(options.output_path)&&isempty(options.figname)
        % onset
        print(outFig, '-dpng', '-r200', [options.output_path, '\',options.addname,'PETH_', num2str(k, '%02d'), '-', behavName{k},'.png']);
        savefig(outFig,[options.output_path, '\',options.addname,'PETH_', num2str(k, '%02d'), '-', behavName{k},'.fig'])
        % offset
        % print(outFig, '-dpng', '-r200', [options.output_path, '\offset_PETH_', num2str(k, '%02d'), '-', behavName{k},'.png']);
    elseif ~isempty(options.output_path)&&~isempty(options.figname)
        print(outFig, '-dpng', '-r200', [options.output_path, '\',options.addname,'PETH_', options.figname{k},'.png']);
        savefig(outFig,[options.output_path, '\',options.addname,'PETH_', options.figname{k},'.fig'])
    end
end
end

function [p,ax] = plotEvent(X,Y,textTitle,pre,post)
hold on
line([0 0], [-1 1], 'color', 'r')
ylim([min(Y)-(max(Y)-min(Y))*0.1, max(Y)+(max(Y)-min(Y))*0.1])
p = plot(X,smooth(Y, 2));
ax = gca;
title(textTitle)
xlim([pre, post])
end