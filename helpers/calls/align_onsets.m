function align_onsets(savedir, birdname, subf)

sfs = uigetfile_n_dir(fullfile(savedir, birdname, subf));

for d = 1:length(sfs)
    sf = cell2mat(sfs(d));
    cd(fullfile(sf, 'cmpJamm', 'Ch1'))
    
    notmats = dir('*.mat');
    notmats = notmats(~contains({notmats.name}, 'PostBlock'));
    
    for i = 1:length(notmats)
        notmat_fname = fullfile(notmats(i).folder, notmats(i).name);
        load(notmat_fname)
        onsets = onsets/1000;
        offsets = offsets/1000;
        
        % merge segs that are too close
        gaps = onsets(2:end) - offsets(1:end-1);
        shortgaps = find(gaps < 0.1);
        onsets(shortgaps+1) = [];
        offsets(shortgaps) = [];
        labels(shortgaps) = [];
        
        % load audio data
        [wav,fs,DOFILT,ext,addtlOut] = ReadDataFile(notmat_fname, 0);
        [sm,sp,t,f] = SmoothData(wav, fs, DOFILT,  'hanningfirff');
        
        chunksz = 2000;
        dsamp = 1;
        lim = chunksz/dsamp;
%         fs_s = dsamp/fs;
        
        time_s = [1:length(sm(1:dsamp:end))] * dsamp/fs;
        ds_sm = sm(1:dsamp:end);
        
        %     time_s = (1:length(sm)) * (1/fs);
        %     ds_sm = sm;
        
        % look at the surrounding chunk
        for j = 1:length(onsets)
            idx = min(find(time_s > onsets(j)));

            if idx < lim
                chunk = ds_sm(1:idx+lim);
                idx = lim;
            elseif idx+lim > length(ds_sm)
                chunk = ds_sm(idx-lim:end);
            else
                chunk = ds_sm(idx-lim:idx+lim);
            end
            
            % smooth w sliding window
            window = 200;
            smooth_chunk = nan(1, length(chunk));
            for k = 1:length(chunk)
                if k < length(chunk)-window
                    smooth_chunk(k) = mean(chunk(k:k+window));
                else
                    smooth_chunk(k) = mean(chunk(k:end));
                end
            end
            
            % find where slope changes
            smooth_chunk = smooth_chunk*1e8; % works better w ischange
            [pts, s1, ~] = ischange(smooth_chunk, 'linear', threshold = 100);
            slopes = s1(pts);
            
            if isempty(slopes)
                % ? sometimes this happens idk
                continue
            elseif all(0.3 > slopes)
                % dont change
                continue
            else
                % adjust onset
                s2 = find(pts == 1);
                sidx = min(find(slopes > 0.3));
                m = (idx - chunksz) + (s2(sidx));
                onsets(j) = time_s(m);
            end
        end
        % plot(smooth_subset)
        
        onsets = onsets*1000;
        offsets = offsets*1000;
        save(notmat_fname, "WhispLabel", "fname", "Fs", "labels", "onsets", "offsets",...
            "min_int", "min_dur", "threshold", "sm_win")
        
    end
end