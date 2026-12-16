filedir = 'Y:\public\mikey_public\female_preference\tempo_stimuli';
birdnames = getdirs(filedir);
D = [];
gapchange = {-75, -50, -25, 0, 25, 50, 75};

% phenotypebird tempo
for z = 4:length(birdnames)

    % phenotypebird tempo
    bf = fullfile(birdnames(z).folder, birdnames(z).name);
    d = getdirs(bf);
    nsd = d(strcmp({d.name}, 'natural_tempo'));

    nsdir = fullfile(nsd.folder, nsd.name);
    nsfiles = dir(fullfile(nsdir, '*.not.mat'));

    if isempty(nsfiles)
        wavs = dir(fullfile(nsdir, '*.wav'));
        for i = 1:length(wavs)
            WhispSegFile(fullfile(wavs(i).folder, wavs(i).name), 'male')
        end

        nsfiles = dir(fullfile(nsdir, '*.not.mat'));
    end

    allsyls = [];

    for i = 1:length(nsfiles)
        data = load(fullfile(nsfiles(i).folder, nsfiles(i).name));
        allsyls = [allsyls length(data.onsets)];
    end

    headers = {'Subject', 'GapChange', 'TempoMean', 'TempoSEM', 'BaseFreq', 'BestFreq', 'nGOF_IQR'};
    tempdata = table('size', [length(d) 7],...
        'variabletypes',["string", "double", "double", "double", "double", "double", "double"],...
        'variablenames', headers);

    for j = 1:length(d)
        sdir = fullfile(d(j).folder, d(j).name);
        sfiles = dir(fullfile(sdir, '*.not.mat'));

        parts = split(d(j).name, '_');
        if contains(d(j).name, 'increase')
            c = str2num(parts{1});
        elseif contains(d(j).name, 'decrease')
            c = str2num(append('-', parts{1}));
        elseif strcmp(d(j).name, 'natural_tempo')
            c = 0;
        end

        bouttempos = [];
        peaks = [];
        nGOF = [];

        for i = 1:length(sfiles)
            data = load(fullfile(sfiles(i).folder, sfiles(i).name));
            onsets = sort(data.onsets);
            offsets = sort(data.offsets);

            t = (offsets(end) - onsets(1))/1000;
            bouttempos(i) = allsyls(i)/t;

            % fft best freq
            if c ~= 0
                [ons, offs] = calcgapchange(onsets, offsets, c);
            else
                ons = onsets;
                offs = offsets;
            end

            [pks, amps, GOF] = fft_beatfreq(ons, offs, 5);

            peaks = [peaks, pks];
            nGOF = [nGOF, GOF];
        end
        % 
        % idx = isoutlier(nGOF);
        % peaks = peaks(~idx);
        % nGOF = nGOF(~idx);

        if ~isempty(peaks)
            h = lscv(peaks);
            if h > 1.75
                h = 1.75;
            end
            [cx, dx] = ksdensity(peaks, 'Bandwidth', h);
            [~, ms] = findpeaks(cx, dx, 'SortStr', 'descend');
            basefreq = min(ms);
            bestfreq = ms(1);
            [q1, q2] = iqr(nGOF);

            % plot
            f = figure;
            f.Position = [0, 0, 400, 300];

            ax = gca;
            plot(dx, cx,...
                'Color', '#b10ae8',...
                'LineWidth', 2)
            set(ax, 'TickDir', 'out',...
                'XTickLabelRotation', 0,...
                'TickLength', [0.02,0.02],...
                'LineWidth', 1.5,...
                'Box', 'off');
            set(findobj(ax,'-property','FontName'),...
                'FontSize', 9,...
                'FontName','Arial')
            xlabel('Frequency (Hz)')
            ylabel('Probability density')
            title(append(birdnames(z).name, ' ', num2str(c), '% gap change'))
        else
            bestfreq = NaN;
            q1 = NaN;
            q2 = NaN;
        end

        tempdata(j,:).Subject = birdnames(z).name;
        tempdata(j,:).GapChange = c;
        tempdata(j,:).TempoMean = mean(bouttempos);
        tempdata(j,:).TempoSEM = std(bouttempos)/sqrt(length(bouttempos));
        tempdata(j,:).BaseFreq = basefreq;
        tempdata(j,:).BestFreq = bestfreq;
        % tempdata(j,:).nGOF_IQR = mat2cell([q1 q2], 1, 3);
    end

    tempdata = sortrows(tempdata, 'GapChange');
    D = [D; tempdata];

    % % plot
    % f = figure;
    % f.Position = [0, 0, 500, 300];
    %
    % ax = gca;
    % hold on
    %
    % errorbar(tempdata.GapChange, tempdata.TempoMean, tempdata.TempoSEM,...
    %     'Marker', 'o',...
    %     'MarkerSize', 8,...
    %     'MarkerFaceColor', 'k',...
    %     'Color', 'k',...
    %     'LineWidth', 1.5,...
    %     'CapSize', 0)
    % xticks(tempdata.GapChange)
    % xlabel('gap change (%)',...
    %     'FontWeight', 'bold')
    % ylabel('tempo (syls/sec)',...
    %     'FontWeight', 'bold')
    %
    % set(ax, 'TickDir', 'out',...
    %     'XTickLabelRotation', 0,...
    %     'TickLength', [0.02,0.02],...
    %     'LineWidth', 1.5);
    % set(findobj(ax,'-property','FontName'),...
    %     'FontSize', 9,...
    %     'FontName','Arial')
    % set(ax,'Layer', 'Top')
    % title(b{1})
end

sf = fullfile(filedir, 'tempo_stimuli_phenotype.csv');
fprintf('Saving file ...')
writetable(D, sf);
fprintf(' done\n')

function d = getdirs(filedir)

d = dir(filedir);
d = d(~ismember({d.name},{'.','..'}));
d = d([d.isdir]);

end