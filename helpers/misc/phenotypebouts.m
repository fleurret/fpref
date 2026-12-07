filedir = 'Y:\public\mikey_public\female_preference\tempo_stimuli';
fftdir = 'Y:\public\mikey_public\female_preference\phase2_tempo_stimuli';
birdnames = getdirs(filedir);
D = [];

% phenotypebird tempo
for z = 1:length(birdnames)
    
    % fft analysis
    % segment songs
    fullsongs = dir(fullfile(fftdir, birdnames(z).name, '*.mat'));
    if isempty(fullsongs)
        songwavs = dir(fullfile(fftdir, birdnames(z).name, '*.wav'));

        for i = 1:length(songwavs)
            WhispSegFile(fullfile(songwavs(i).folder, songwavs(i).name), 'male')
        end

        fullsongs = dir(fullfile(fftdir, birdnames(z).name, '*.mat'));
    end


    % phenotypebird tempo
    bf = fullfile(birdnames(z).folder, birdnames(z).name);
    d = getdirs(bf);

    % find normal stims
    nsdir = d(contains({d.name}, 'natural_tempo'));
    nsdirpth = fullfile(nsdir.folder, nsdir.name);
    nsfiles = dir(fullfile(nsdirpth, '*.not.mat'));

    if isempty(nsfiles)
        nswavs = dir(fullfile(nsdirpth, '*.wav'));
        for i = 1:length(nswavs)
            WhispSegFile(fullfile(nswavs(i).folder, nswavs(i).name), 'male')
        end

        nsfiles = dir(fullfile(nsdirpth, '*.not.mat'));
    end

    headers = {'bout_id', 'change', 'syllables', 'length'};
    alldata = table('size', [length(nsfiles) 4],...
        'variabletypes',["string", "double", "double", "double"],...
        'variablenames', headers);

    for i = 1:length(nsfiles)
        b = split(nsfiles(i).name, '_');
        [syls, t] = phenotype(nsfiles(i).folder, nsfiles(i).name);

        alldata(i,:).bout_id = b(2);
        alldata(i,:).change = 0;
        alldata(i,:).syllables = syls;
        alldata(i,:).length = t;
    end

    % loop through adjusted stim
    asdir = d(contains({d.name}, 'adjusted_tempo'));
    asdirpth = fullfile(asdir.folder, asdir.name);
    asfolders = getdirs(asdirpth);

    for i = 1:length(asfolders)

        f = fullfile(asfolders(i).folder, asfolders(i).name);
        b = split(asfolders(i).name, '_');

        % find syls from table
        bd = alldata(strcmp(alldata.bout_id, b(2)),:);
        bsyls = bd.syllables;

        wavs = dir(fullfile(f, '*.wav'));

        tempdata = table('size', [length(wavs) 4],...
            'variabletypes',["string", "double", "double", "double"],...
            'variablenames', headers);

        for j = 1:length(wavs)
            [wav, fs] = audioread(fullfile(wavs(j).folder, wavs(j).name));
            t = length(wav)/fs;

            parts = split(wavs(j).name, '_');
            if contains(parts{5}, 'increase')
                c = str2num(parts{3});
            elseif contains(parts{5}, 'decrease')
                c = str2num(append('-', parts{3}));
            end

            tempdata(j,:).bout_id = parts{2};
            tempdata(j,:).change = c;
            tempdata(j,:).syllables = bsyls;
            tempdata(j,:).length = t;
        end

        alldata = [alldata; tempdata];
    end

    % get final tempo
    variants = unique(alldata.change);

    findata = table('size', [length(variants) 8],...
        'variabletypes',["string", "double", "double", "double", "double", "double", "double", "double"],...
        'variablenames', {'subject', 'change', 'tempo', 'sem',...
        'basefreq', 'basefreqGOF', 'bestfreq', 'bestfreqGOF'});

    for i = 1:length(variants)
        v = alldata(alldata.change == variants(i),:);
        bts = v.syllables./v.length;

        findata(i,:).subject = birdnames(z).name;
        findata(i,:).change = variants(i);
        findata(i,:).tempo = mean(v.syllables./v.length);
        findata(i,:).sem = std(v.syllables./v.length)/sqrt(height(v));

        % find corresponding song and calculate best freq
        if variants(i) < 0
            pat = append(num2str(abs(variants(i))), '_gap_decrease');
        elseif variants(i) > 0
            pat = append(num2str(abs(variants(i))), '_gap_increase');
        elseif variants(i) == 0
            pat = append(birdnames(z).name, '.wav.not.mat');
        end

        varsong = fullsongs(contains({fullsongs.name}, pat));
        load(fullfile(varsong.folder, varsong.name))
        [pks, amps, GOF] = fft_beatfreq(onsets, offsets, 10);

        % find base multiples
        p = round(pks);
        dfs = p - min(p);
        idx = dfs < 3;
        basebf = pks(idx);
        basegof = GOF(idx);

        findata(i,:).basefreq = basebf(1);
        findata(i,:).basefreqGOF = basegof(1);
        findata(i,:).bestfreq = pks(1);
        findata(i,:).bestfreqGOF = GOF(1);
    end

    D = [D; findata];

    % plot
    % f = figure;
    % f.Position = [0, 0, 500, 300];
    % 
    % ax = gca;
    % hold on
    % 
    % errorbar(findata.change, findata.tempo, findata.sem,...
    %     'Marker', 'o',...
    %     'MarkerSize', 8,...
    %     'MarkerFaceColor', 'k',...
    %     'Color', 'k',...
    %     'LineWidth', 1.5,...
    %     'CapSize', 0)
    % xticks(findata.change)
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

function [syls, t] = phenotype(foldername, filename)

data = load(fullfile(foldername, filename));
syls = length(data.onsets);

% find wav file
wf = erase(filename, '.not.mat');
[wav, fs] = audioread(fullfile(foldername, wf));
t = length(wav)/fs;

end