function delete_intro(filedir, subjs, varargin)

for i = 1:length(subjs)
    f = fullfile(filedir, subjs(i), 'screening_1', 'song');
    mats = dir(fullfile(cell2mat(f), '*.not.mat'));

    fprintf('Removing intro notes for %s...', cell2mat(subjs(i)))

    if nargin > 2
        startseq = varargin{1};
    end

    if nargin > 3
        intros = varargin{2};
    end

    for j = 1:length(mats)
        data = load(fullfile(mats(j).folder, mats(j).name));

        idx = data.labels == '-' | data.labels == 'i';

        if any(idx == 1)
            data.autolabels(idx) = [];
            data.labels(idx) = [];
            data.onsets(idx) = [];
            data.offsets(idx) = [];
            % data.WhispLabel(idx) = [];
        end

        if isvarname(startseq)
            onsets = data.onsets;
            offsets = data.offsets;

            idx = find((onsets(2:end)-offsets(1:end-1)) < 500)+1; % Maxmimum gap between 'bouts'
            idxdiff = (diff(idx));
            f = find(diff([0,idxdiff',0]==1));

            if isempty(f)
                continue
            else
                % Get contiguous segments of syllables
                startcontigidx = f(1:2:end-1);  % Start indices
                stopcontigidx = f(2:2:end);
                contigdur = f(2:2:end)-startcontigidx; % length of contig sequences

                mincontig = 10;
                killidx = find(contigdur < mincontig);
                
                startcontigidx(killidx) = [];
                stopcontigidx(killidx) = [];

                sidx = [];

                for m = 1:length(startcontigidx)
                    
                    boutlabels = data.labels(startcontigidx(m):stopcontigidx(m)+1);

                    startseqp = min(strfind(boutlabels, startseq));

                    if isempty(startseqp)
                        sidx = (startcontigidx(m):stopcontigidx(m)+1);
                        % data.autolabels(sidx) = [];
                        data.labels(sidx) = [];
                        data.onsets(sidx) = [];
                        data.offsets(sidx) = [];
                        % data.WhispLabel(sidx) = [];

                        startcontigidx = startcontigidx-(length(sidx)-1);
                        stopcontigidx = stopcontigidx-(length(sidx)-1);

                    elseif startseqp > 1 && ismember(boutlabels(1), intros)
                        sidx = startcontigidx(m):(startcontigidx(m)+startseqp)-length(startseq);
                        data.autolabels(sidx) = [];
                        data.labels(sidx) = [];
                        data.onsets(sidx) = [];
                        data.offsets(sidx) = [];
                        % data.WhispLabel(sidx) = [];

                        startcontigidx = startcontigidx-length(sidx);
                        stopcontigidx = stopcontigidx-length(sidx);
                    end
                end
            end
        end

        save(fullfile(mats(j).folder, mats(j).name), '-struct', 'data')
    end

    fprintf('done \n')
end