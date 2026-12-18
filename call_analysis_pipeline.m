%% SET VARIABLES

birdname = 'or25rd67';
    %'wh26wh27'; %'or25rd67'; %'yw51gr72'; %'wh37gr58' 'or87yw46'; 'wh99pu92'
savedir = 'Y:\Brainard\Analysis\Female preference';
subf = 'pref_retest';

%% EVSONGANALY
        sf = uigetdir(fullfile(savedir, birdname, subf));
        cd(fullfile(sf, 'cmpJamm', 'Ch1'))
        
        evsonganaly
%%        
%         refilterch(savedir, birdname, subf)
        align_onsets(savedir, birdname, subf);
        
%% CONCATENATE DATA

        %% Combined subject .csv for R
        % saves a CSV file with all subjects for R analysis
        % concat_data(savedir, type)
        % type: 'testing', 'pref_retest', 'tempo_test'
        
%         concat_data(savedir, 'pref_test')
        
        %% Add SI/dprime to relationship coefficient files
        
        rcoeff_preference(savedir, 1)

        %% Concat female and stimulus phenotype
        
        
%% ANALYSIS -- STIMULUS PREFERENCE
        
        %% Count number of calls for each stimulus
        % saves a CSV file with number of calls for each block/postblock in
        % each session
        % plots block/postblock calls by session;
        %       total block + postblock calls across sessions
        %       call persistence across sessions
        
        % countcalls(savedir, birdname, sv)
        % sv: 'save' a CSV file for new subject
        %     'load' previously saved CSV file if you just want plots

        countcalls(savedir, birdname, 'save')
        
        %% Selectivity index
        % calculates and plots selectivity index for each session/average
        % across sessions
        
        prefsi(savedir, birdname)
        
        %% dprime
        % calculates and plots d' for each session/average across sessions
         
        prefdprime(savedir, birdname)

%% ANALYSIS -- TEMPO PREFERENCE

        %% Plot session call raster
        % plots raster for block calls by session
        % callraster(savedir, birdname)
        
        callraster(savedir, birdname)
        
        %% Count normalized calls per stimulus
        % saves a CSV file with number of calls for each block/postblock in
        % each session
        % plots block/postblock calls by session;
        %       total block + postblock calls across sessions
        %       call persistence across sessions
        
        % countcalls_tempo(savedir, birdname, sv)
        % sv: 'save' a CSV file for new subject
        %     'load' previously saved CSV file if you just want plots
        
        countcalls_tempo(savedir, birdname, 'save')
       
        %% Selectivity index
        % calculates and plots selectivity index for each session/average
        % across sessions
        
        prefsi_tempo(savedir, birdname)
        
        %% dprime
        % calculates and plots d' for each session/average across sessions
        
        prefdprime_tempo(savedir, birdname)
        
        %% Rhythm/isochrony
        
        call_phenotype(savedir, birdname, 'save')
        
%% GROUP LEVEL ANALYSIS

cmlist = {'rd76bk40', 'rd68rd95', 'or25rd67', 'or87yw46', 'yw51gr72',...
    'wh37gr58', 'gr58bk43', 'bu95bu15', 'pk54bu44', 'wh99pu92', 'rd3pu50',...
    'wh26wh27'};
cm = [60,9,9;... % rd76bk40
    155,13,13;... % rd68rd95
    242,124,92;... % or25rd67
    242,205,59;... % or87yw46
    197,230,86;... % yw51gr72
    90,200,130;... % wh37gr58
    11,99,65;... % gr58bk43
    75,184,214;... % bu95bu15
    49,47,212;... % pk54bu44
    194,176,255;... % wh99pu92
    167,55,203;... % rd3pu50
    188,188,188]./255; % wh26wh27
savedir = 'Y:\Brainard\Analysis\Female preference';
        
        %% Tempo phenotype v preferred stimulus tempo
        % plots correlation between call tempo/preferred tempo across birds
        
        tempo_corr(savedir, cmlist, cm)
        
        %% Harmonic distance of tempo stims vs dprime
        har_dist(savedir, cmlist, cm)

        %% Tempo phenotype v stimulus selectivity
        
        selectivity_corr2(savedir, cmlist, cm)
        
        %% Tempo phenotype v total calls
        
        callamount_corr(savedir, cmlist, cm)
        
        %% Relationship coefficient v stimulus selectivity
        
        rcoeff_corr(savedir, cmlist, cm, 'females')