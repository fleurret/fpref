filedir = 'Y:\public\mikey_public\female_preference\tempo_stimuli';
birdnames = getdirs(filedir);
D = [];

% phenotypebird tempo
for z = 1:length(birdnames)

    % phenotypebird tempo
    bf = fullfile(birdnames(z).folder, birdnames(z).name);
    d = getdirs(bf);

    headers = {'Subject', 'GapChange', 'TempoMean', 'TempoSEM', 'BaseFreq', 'BestFreq', 'nGOF_IQR'};
    tempdata = table('size', [length(d) 7],...
        'variabletypes',["string", "double", "double", "double", "double", "double", "double"],...
        'variablenames', headers);

    for j = 1:length(d)
        sdir = fullfile(d(j).folder, d(j).name);
        sfiles = dir(fullfile(sdir, '*.not.mat'));

        if isempty(sfiles)
            wavs = dir(fullfile(sdir, '*.wav'));
            for i = 1:length(wavs)
                WhispSegFile(fullfile(wavs(i).folder, wavs(i).name), 'male')
            end

            sfiles = dir(fullfile(sdir, '*.not.mat'));
        end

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

            % phenotypebird tempo
            b = split(sfiles(i).name, '_');
            data = load(fullfile(sfiles(i).folder, sfiles(i).name));
            t = (data.offsets(end) - data.onsets(1))/1000;
            tempo = length(data.onsets)/t;
            bouttempos = [bouttempos tempo];

            % fft best freq
            [pks, amps, GOF] = fft_beatfreq(data.onsets, data.offsets, 10);
            peaks = [peaks, pks];
            nGOF = [nGOF, GOF];
        end

        if ~isempty(peaks)
            [cx, dx] = ksdensity(peaks, 'Bandwidth', 1);
            [~, ms] = findpeaks(cx, dx, 'MinPeakProminence', 0.02, 'SortStr', 'descend');
            basefreq = min(ms);
            bestfreq = dx(find(cx == max(cx)));
            [q1, q2] = iqr(nGOF);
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

        tempdata = sortrows(tempdata, 'GapChange');
    end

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