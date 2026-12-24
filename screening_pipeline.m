%% SET VARIABLES
% subjs = {'rd11bu87', 'bk12wh43', 'rd34rd61', 'or6pu10', 'gr22bu12', 'or7pu70', 'pu7bk39', 'bu85bu97', 'rd14rd74', 'or14pu27', 'pk82rd13'};
subjs = {'pk21rd67', 'gr63bk85', 'pk84rd59'};

% sex = 'male';
% callfilen = 500;
% songfilen = 250;

sex = 'female';
callfilen = 500;
songfilen = 0;

jdir = 'Y:\public\screening'; % juvenile screening data folder
jsavedir = 'Y:\public\Juvenile_Call_Phenotyping'; % juvenile screening output folder
adir = 'Y:\public\adult_screening'; % adult screening data folder
asavedir = 'Y:\public\adult_screening_whisperseg_output'; % adult screening output folder

datadirs = {jdir, jsavedir; adir, asavedir};

        %% WhisperSeg

        whisperseg_wrapper(subjs, sex, datadirs, callfilen, songfilen, 0)
        
        %% PhenotypeBird

        phenotypebird_wrapper(subjs, datadirs, 'lite', 0)
       
        %% PhenotypeBird each day
        
        subjs =  {'or31yw31'}; %, 'rd10pu97'};
        savedir = 'F:\rose\analysis\female preference';

        for i = 1:length(subjs)
            birdname = subjs{i};
            filedir = fullfile(jsavedir, birdname, 'screening_1');
            phenotype_by_day(filedir, savedir, birdname, 'juv')
        end
        
        %% Rhythm

        [dx, cx] = rhythm(subjs, sex, datadirs, 1);

        % savedir = 'F:\rose\analysis\female preference';
        % call_similarity(subjs, datadirs, savedir, 2, 0)
       

        %% Check on evsonganaly

        evsonganaly