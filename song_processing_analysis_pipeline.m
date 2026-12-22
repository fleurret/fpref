%% STIMULI

        %% Tempo/rhythm measures for tempo-adjusted stimuli
        % outputs .csv file 
        filedir = 'Y:\public\mikey_public\female_preference\tempo_stimuli';
        phenotypebouts(filedir)


%% DADS

        %% Variables
        source_folder = 'F:\rose\analysis\female preference\dads';          % .not.mat files AND their .cbin/.wav, side by side (sub-folders searched too)
        birds         = {'rd11bu87', 'bk12wh43', 'rd34rd61', 'or6pu10', 'gr22bu12', 'or7pu70', 'pu7bk39', 'bu85bu97', 'rd14rd74', 'or14pu27', 'pk82rd13'};                % bird ids; each must appear in the file or folder names
        output_folder = 'F:\rose\analysis\female preference\dads_labelled_20261221';
        datadirs = {'', 'F:\rose\analysis\female preference\dads_labelled_20261221\no_intro_notes'};

        %% Relabel wseg outputs w/ Annie's pipeline
        
        label_birds(source_folder, birds, output_folder)

        %% Delete intro notes
                  
        birds = {'pu7bk39'};
        delete_intro(datadirs(2), birds, 'cce', {'a', 'b', 'j', 'c'})

        %% PhenotypeBird
        
        phenotypebird_wrapper(birds, datadirs, 'full', 1)

        %% Rhythm
        
        [~, ~] = rhythm(birds, 'male', datadirs, 1);