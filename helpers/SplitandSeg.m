function SplitandSeg(filedir, savedir, birdname, subf)

d = uigetfile_n_dir(fullfile(filedir, subf));

for f = 1:length(d)
    fnames = dir(cell2mat(fullfile(d(f), '*.wav')));
    
    % which session
    dd = split(d(f), '\');
    session = cell2mat(dd(contains(dd, 'session')));
    
    if ~isfolder(fullfile(savedir, birdname))
        mkdir(fullfile(savedir, birdname))
    end

    try
        cd(fullfile(savedir, birdname, subf, session))
    catch ME
        if strcmp(ME.identifier,'MATLAB:cd:NonExistentFolder')
           mkdir(fullfile(savedir, birdname, subf, session))
           cd(fullfile(savedir, birdname, subf, session))
        end
    end
    
    for i = 1:length(fnames)
        [dat fs] = audioread(fullfile(fnames(i).folder,fnames(i).name));
        Ch1Dat = dat(:,1);
        Ch2Dat = dat(:,3);
        
        % lets try to filter Ch1 to help whisperseg
        if ~contains(fnames(i).name, 'Post')
            Ch1out = filterch(Ch1Dat, Ch2Dat);
        else
            Ch1out = Ch1Dat;
        end
        
        Ch1Name = replace(fnames(i).name,'.wav','Ch1.wav');
        Ch1oName = replace(fnames(i).name,'.wav','Ch1nofilter.wav');
        Ch2Name = replace(fnames(i).name,'.wav','Ch2.wav');
        audiowrite(Ch1oName,Ch1Dat,fs)
        audiowrite(Ch1Name,Ch1out,fs)
        audiowrite(Ch2Name,Ch2Dat,fs)

        WhispSegFile(Ch1Name, 'female')
        WhispSegFile(Ch2Name, 'female')
    end
    
    % copy over the OnsetLog also
    ts = dir(fullfile(filedir, subf, session, '*.txt'));
    o = ts(contains({ts.name}, 'OnsetLog'));
    p = ts(contains({ts.name}, 'Params'));
    
    copyfile(fullfile(o.folder, o.name), fullfile(savedir, birdname, subf, session, o.name))
    copyfile(fullfile(p.folder, p.name), fullfile(savedir, birdname, subf, session, p.name))
end