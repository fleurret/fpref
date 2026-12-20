function prefdprime(savedir, birdname)

% load data
cm = [69,129,92; 166,195,177]./255;
d = cell2mat(uigetfile_n_dir(fullfile(savedir, birdname)));
D = readtable(fullfile(d, append(birdname, '_calls.csv')));

% only blocks
D = D(strcmp(D.BlockType, 'Block'),:);

sessions = sort(unique(D.Session));
stims = unique(D.Stimulus);

% plot across sessions
f = figure;
f.Position = [0, 0, 800, 1800];

tiledlayout(round(length(sessions)/2), 2,...
    'Padding', 'compact',...
    'TileSpacing', 'compact');

allY = [];

for i = 1:length(sessions)
    sessiondata = D(D.Session == sessions(i),:);
    Y = nan(1, length(stims));
    
    for j = 1:length(stims)
        stimulusdata = sessiondata(contains(sessiondata.Stimulus, stims(j)),:);
        otherstims = sessiondata(~contains(sessiondata.Stimulus, stims(j)),:);
        
        if ~isempty(stimulusdata)
            a = stimulusdata.NumCalls;
            b = otherstims.NumCalls;
            
            if isnan(calcd(a, b))
                Y(j) = 0;
            else
                Y(j) = calcd(a, b);
            end
        end
    end
    
    allY = [allY; Y];
    ax(i) = nexttile;
    
    set(ax(i), 'TickDir', 'out',...
        'XTickLabelRotation', 0,...
        'TickLength', [0.02,0.02],...
        'LineWidth', 1.5);
    set(findobj(ax(i),'-property','FontName'),...
        'FontSize', 9,...
        'FontName','Arial')
    hold on
    
    plot(ax(i), Y,...
        'Marker', 'o',...
        'MarkerSize', 8,...
        'MarkerFaceColor', cm(1,:),...
        'Color', cm(1,:),...
        'LineWidth', 1.5)
    
    xticks(1:length(stims))
    xticklabels(stims)
    xlim([0.5 length(stims)+0.5])
    ylabel(ax,'d''',...
        'FontWeight', 'bold')
    title(['Session ', num2str(i)])
    set(ax(i) ,'Layer', 'Top')
end

linkaxes(ax, 'y')
sgtitle(birdname)

% save
fn = fullfile(d, append(birdname, '_dprime_by_session.pdf'));
fprintf('Saving %s ...', fn)
exportgraphics(f, fn,...
    'ContentType', 'vector')
fprintf(' done\n')

clear f

% plot average
f = figure;
f.Position = [0, 0, 400, 250];
ax = gca;
hold on

set(ax, 'TickDir', 'out',...
    'XTickLabelRotation', 0,...
    'TickLength', [0.02,0.02],...
    'LineWidth', 1.5);
set(findobj(ax,'-property','FontName'),...
    'FontSize', 9,...
    'FontName','Arial')

X = 1:length(stims);
Y = mean(allY, 'omitnan');
sem = std(allY, 'omitnan')/sqrt(height(allY));

errorbar(X, Y, sem,...
    'Marker', 'o',...
    'MarkerSize', 8,...
    'MarkerFaceColor', cm(1,:),...
    'Color', cm(1,:),...
    'LineWidth', 1.5,...
    'CapSize', 0)

xticks(1:length(stims))
xticklabels(stims)
xlim([0.5 length(stims)+0.5])
ylabel(ax,'d''',...
    'FontWeight', 'bold')
set(ax, 'Layer', 'Top')

sgtitle(birdname)

% save
fn = fullfile(d, append(birdname, '_dprime_average.pdf'));
fprintf('Saving %s ...', fn)
exportgraphics(f, fn,...
    'ContentType', 'vector')

fprintf(' done\n')

clear f

% plot average
f = figure;
f.Position = [0, 0, 400, 250];
ax = gca;
hold on

set(ax, 'TickDir', 'out',...
    'XTickLabelRotation', 0,...
    'TickLength', [0.02,0.02],...
    'LineWidth', 1.5);
set(findobj(ax,'-property','FontName'),...
    'FontSize', 9,...
    'FontName','Arial')

X = 1:length(stims);
Y = nan(1, length(stims));

for i = 1:length(stims)
    stimulusdata =  D(strcmp(D.Stimulus, stims(i)),:);
    otherdata = D(~strcmp(D.Stimulus, stims(i)),:);
    
    a = stimulusdata.NumCalls;
    b = otherdata.NumCalls;
    
    if isnan(calcd(a, b))
        Y(i) = 0;
    else
        Y(i) = calcd(a, b);
    end
    
    color = cm(1, :);
    scatter(X(i), Y(i),...
        'Marker', 'o',...
        'MarkerFaceColor', color,...
        'MarkerEdgeColor', color,...
        'SizeData', 75)
end

p = plot(X, Y,...
    'Marker', 'none',...
    'Color', color,...
    'LineWidth', 1.5);
uistack(p, 'bottom')

xticks(1:length(stims))
xticklabels(stims)
xlim([0.5 length(stims)+0.5])
ylim([ax.YLim(1)-0.5 ax.YLim(2)+0.5])
ylabel(ax,'d''',...
    'FontWeight', 'bold')
set(ax, 'Layer', 'Top')

sgtitle(birdname)

% save
fn = fullfile(d, append(birdname, '_dprime.pdf'));
fprintf('Saving %s ...', fn)
exportgraphics(f, fn,...
    'ContentType', 'vector')
fprintf(' done\n')