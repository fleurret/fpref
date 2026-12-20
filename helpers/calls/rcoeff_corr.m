function rcoeff_corr(savedir, cmlist, cm, id)

fn = append(id, '_rcoeff.csv');
R = readtable(fullfile(savedir, fn));

% match
D = readtable(fullfile(savedir, 'female_phenotypes.csv'));

subjects = unique(R.Subject);
s = split(subjects, '_');
subjects = s(:,1);

vars = {'dprime'};

% f = figure;
% f.Position = [0, 0, 300, 300];
% Ax = gca;
% set(Ax, 'box', 'off',...
%     'TickDir', 'out',...
%     'XTickLabelRotation', 0,...
%     'TickLength', [0.02,0.02],...
%     'LineWidth', 1.5);
% set(findobj(Ax,'-property','FontName'),...
%     'FontSize', 9,...
%     'FontName','Arial')
% hold on
% 
% X = [];
% Y = [];
% MP = nan(1, length(subjects));
% LP = nan(1, length(subjects));
% 
% for i = 1:length(subjects)
%     r = R(contains(R.Subject, subjects(i)),:);
%     d = D(contains(D.Subject, subjects(i)),:);
%     den = max(r.r);
%     
%     rmp = r(contains(r.Stim, d.MP),:);
%     MP(i) = rmp.r/den;
%     rlp = r(contains(r.Stim, d.LP),:);
%     LP(i) = rlp.r/den;
%     
%     f2 = figure;
%     f2.Position = [0, 0, 300, 300];
%     ax = gca;
%     hold on
%     
%     match = find(strcmp(subjects(i), cmlist));
%     color = cm(match,:);
%     
%     for j = 1:length(vars)
%         ax(j) = nexttile;
%         hold on
%         
%         yval = cell2mat(vars(j));
%         x = r.r;
%         y = r.(yval);
%         
%         scatter(ax(j), x, y,...
%             'Marker', 'o',...
%             'MarkerFaceColor', color,...
%             'MarkerEdgeColor', 'none',...
%             'MarkerFaceAlpha', 1,...
%             'SizeData', 80)
%         
%         coefficients = polyfit(x, y, 1);
%         xFit = linspace(min(x), max(x), 1000);
%         yFit = polyval(coefficients, xFit);
%         
%         line(ax(j),xFit,yFit, ...
%             'Color', 'k', ...
%             'LineWidth',3);
%         [R1, P] = corr(x, y,...
%             'Type', 'Pearson');
%         str = sprintf('R = %1.3f, p = %1.3f \n', R1, P);
%         T = text(max(xlim), min(ylim), str);
%         set(findobj(T),...
%             'FontSize', 9,...
%             'FontName', 'Arial',...
%             'HorizontalAlignment', 'right');
%         
%         
%         xlabel(ax(j), append(id, ' relationship coefficient'))
%         ylabel(ax(j), vars(j))
%         
%         set(ax(j), 'box', 'off',...
%             'TickDir', 'out',...
%             'XTickLabelRotation', 0,...
%             'TickLength', [0.02,0.02],...
%             'LineWidth', 1.5);
%         set(findobj(ax(j),'-property','FontName'),...
%             'FontSize', 9,...
%             'FontName','Arial')
%     end
%     
%     % save
%     fn = fullfile(savedir, subjects(i), append(subjects(i), '_', id, '-singer r coeff.pdf'));
%     fprintf('Saving %s ...', cell2mat(fn))
%     exportgraphics(f2, cell2mat(fn),...
%         'ContentType', 'vector')
%     fprintf(' done\n')
%     close(f2)
%     
% %     sgtitle(subjects(i))
%     
%     X = [X; x];
%     Y = [Y; y];
%     
%     scatter(Ax, x, y,...
%         'Marker', 'o',...
%         'MarkerFaceColor', color,...
%         'MarkerEdgeColor', 'none',...
%         'MarkerFaceAlpha', 1,...
%         'SizeData', 80)
% end
% 
% coefficients = polyfit(X, Y, 1);
% xFit = linspace(min(X), max(X), 1000);
% yFit = polyval(coefficients, xFit);
% 
% line(Ax,xFit,yFit, ...
%     'Color', 'k', ...
%     'LineWidth',3);
% 
% % mdl = fitlm(X, Y);
% % [~, ci] = predict(mdl, xFit');
% % 
% % fill(Ax, [xFit'; flip(xFit')], [ci(:,1); flip(ci(:,2))], 'k',...
% %     'FaceAlpha', 0.1,...
% %     'EdgeColor', 'none')
% 
% [R1, P] = corr(X, Y,...
%     'Type', 'Pearson');
% str = sprintf('R = %1.3f, p = %1.3f \n', R1, P);
% T = text(Ax, max(xlim), min(ylim), str);
% set(findobj(T),...
%     'FontSize', 9,...
%     'FontName', 'Arial',...
%     'HorizontalAlignment', 'right');
% 
% xlabel(Ax, append(id, ' - singer r coefficient'))
% ylabel(Ax, 'd''')
% 
% xlim(Ax, [0 1])
% xticks(Ax, [0:0.25:1])
% 
% % save
% fn = fullfile(savedir, append(id, '-singer r coeff.pdf'));
% fprintf('Saving %s ...', fn)
% exportgraphics(f, fn,...
%     'ContentType', 'vector')
% fprintf(' done\n')
% close(f)

% ylim(Ax, [-1 2])
% yticks(Ax, [-1:1:2])

% by singer
clear f

f = figure;
f.Position = [0, 0, 500, 750];
ax = gca;

stims = unique(R.Stim);

for i = 1:length(stims)
   ax(i) = nexttile;
   hold on
   
   singer = R(contains(R.Stim, stims(i)),:);
   X = [];
   Y = [];
   
   for j = 1:height(singer)
       indv = singer(j,:);
       match = find(strcmp(indv.Subject, cmlist));
       color = cm(match,:);
       
       scatter(ax(i), log(indv.r), indv.dprime,...
           'Marker', 'o',...
           'MarkerFaceColor', color,...
           'MarkerEdgeColor', 'none',...
           'MarkerFaceAlpha', 1,...
           'SizeData', 80)
       X = [X, log(indv.r)];
       Y = [Y, indv.dprime];
   end
   
   set(ax(i), 'box', 'off',...
       'TickDir', 'out',...
       'XTickLabelRotation', 0,...
       'TickLength', [0.02,0.02],...
       'LineWidth', 1.5);
   set(findobj(ax(i),'-property','FontName'),...
       'FontSize', 14,...
       'FontName','Arial')
   
   coefficients = polyfit(X, Y, 1);
   xFit = linspace(min(X), max(X), 1000);
   yFit = polyval(coefficients, xFit);
   
   line(ax(i), xFit, yFit, ...
       'Color', 'k', ...
       'LineWidth',3);
   
   [R1, P] = corr(X', Y',...
       'Type', 'Pearson');
   str = sprintf('R = %1.3f, p = %1.3f \n', R1, P);
   T = text(ax(i), max(xlim), min(ylim), str);
   set(findobj(T),...
       'FontSize', 9,...
       'FontName', 'Arial',...
       'HorizontalAlignment', 'right');
   xlabel(ax(i), append(id, ' - singer r'))
   ylabel(ax(i), 'd''')
end

% save
% fn = fullfile(savedir, append(id, '-singer r coeff by singer.pdf'));
% fprintf('Saving %s ...', fn)
% exportgraphics(f, fn,...
%     'ContentType', 'vector')
% fprintf(' done\n')
% close(f)