function rcoeff_preference(savedir, rerunflag)

[f, ff] = uigetfile('*.csv',...
    'Select a file', savedir);
R = readtable(fullfile(ff, f));
R = sortrows(R, 'Subject');

if ismember('dprime', R.Properties.VariableNames) && rerunflag == 0
    error('already added :)')
end

% match
P = readtable(fullfile(savedir, 'female_phenotypes.csv'));

id = erase(f, '_rcoeff.csv');

target = unique(R.Subject);
s = split(target, '_');
target = s(:,1);

P = sortrows(P, 'Subject');
P = P(ismember(P.Subject, target),:);
        
% switch id
%     case 'females'
%         P = sortrows(P, 'Subject');
%         P = P(ismember(P.Subject, target),:);
%     case 'moms'
%         P = sortrows(P, 'Mom');
%         P = P(ismember(P.Mom, target),:);
%     case 'dads'
%         P = sortrows(P, 'Dad');
%         P = P(ismember(P.Dad, target),:);
% end

subjects = P.Subject;

newData = [];

for i = 1:length(subjects)
    if isfile(fullfile(savedir, subjects(i), 'testing', append(subjects(i), '_calls.csv')))
        prefdata = readtable(cell2mat(fullfile(savedir, subjects(i), 'testing', append(subjects(i), '_calls.csv'))));
    elseif isfile(fullfile(savedir, subjects(i), 'pref_test', append(subjects(i), '_calls.csv')))
        prefdata = readtable(cell2mat(fullfile(savedir, subjects(i), 'pref_test', append(subjects(i), '_calls.csv'))));
    else
        prefdata = [];
    end
    
    if isempty(prefdata)
        continue
    else
        r = R(contains(R.Subject, target(i)),:);
        D = prefdata(strcmp(prefdata.BlockType, 'Block'),:);
        
        stims = sort(unique(D.Stimulus));
        SI = [];
        Dprime = [];
        
        for j = 1:length(stims)
            stimulusdata = D(contains(D.Stimulus, stims(j)),:);
            otherstims = D(~contains(D.Stimulus, stims(j)),:);
            
            if ~isempty(stimulusdata)
                
                % dprime
                a = stimulusdata.NumCalls;
                b = otherstims.NumCalls;
                
                if isnan(calcd(a, b))
                    Dprime(j) = 0;
                else
                    Dprime(j) = calcd(a, b);
                end
            end
        end
    end
    
    r = removevars(r, {'avgSI', 'avgdprime'});
    
    if ~ismember('Subject', r.Properties.VariableNames)
        r.Subject = repelem(subjects(i), height(r))';
    end
%     r.avgSI = si(1:6)';
    r.dprime = Dprime(1:6)';
    
    newData = [newData; r];
end

% save
fprintf('Saving %s ...', f)
writetable(newData, fullfile(savedir, f))
fprintf(' done\n')
