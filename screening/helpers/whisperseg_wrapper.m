function whisperseg_wrapper(subjs, sex, datadirs, callfilen, songfilen, rerunflag)

for i = 1:length(subjs)
    birdname = subjs{i};

    switch sex
        case 'male'
            datadirs = {datadirs{2,1}, datadirs{2,2}}; % ignore juvenile
    end

    for j = 1:height(datadirs)
        filedir = fullfile(datadirs{j,1}, birdname);
        savedir = fullfile(datadirs{j,2}, birdname);

        if isfolder(filedir)
            sfs = getdirs(filedir);
            screenings = sfs(contains({sfs.name}, 'screening'));

            if isempty(screenings)
                warning('no screening folders found... switching to days')

                if exist(savedir)
                    dates = {sfs.name};
                    dt = cellfun(@(x) datetime(x, 'InputFormat', 'yyyy_MM_dd'), dates);
                    consec = hours(diff(dt)) == 24;
                    newscr = find(consec == 0);

                    if isempty(newscr) && rerunflag == 0
                        % check
                        if exist(fullfile(savedir, 'screening_1'))
                            fprintf('someone already ran whisperseg on %s \n', fullfile(savedir, 'screening_1'))
                            continue
                        end
                    elseif isempty(newscr) && rerunflag == 1
                        cd(filedir)
                        WhispSegScreenDir(cd, birdname, sex, 'maxcallfiles', callfilen, 'maxsongfiles', songfilen)
                        movefile(fullfile(filedir, birdname), fullfile(savedir, 'screening_1_new'))
                    end

                    scrs = getdirs(savedir);
                    series = {scrs.name};
                    sn = cellfun(@(x) str2num(erase(x, 'screening_')), series);
                    n = sn(end)+1;

                    if exist(fullfile(savedir, append('screening_', num2str(n)))) && rerunflag == 0
                        fprintf('someone already ran whisperseg on %s \n', fullfile(savedir, append('screening_', num2str(n))))
                        continue
                    elseif exist(fullfile(savedir, append('screening_', num2str(n)))) && rerunflag == 1
                        fprintf('fix this dumdum \n')
                    end

                    ndays = dates(newscr(n-1)+1:end);
                    
                elseif exist(savedir) && rerunflag == 1
                    cd(filedir)
                    WhispSegScreenDir(cd, birdname, sex, 'maxcallfiles', callfilen, 'maxsongfiles', songfilen)
                    movefile(fullfile(filedir, birdname), fullfile(savedir, 'screening_1'))
                else
                    cd(filedir)
                    WhispSegScreenDir(cd, birdname, sex, 'maxcallfiles', callfilen, 'maxsongfiles', songfilen)

                    mkdir(savedir)
                    movefile(fullfile(filedir, birdname), fullfile(savedir, 'screening_1'))
                end
            else

                for k = 1:length(screenings)
                    if isfolder(fullfile(savedir, screenings(k).name))
                        if rerunflag == 1
                            cd(fullfile(screenings(k).folder, screenings(k).name))
                            WhispSegScreenDir(cd, birdname, sex, 'maxcallfiles', callfilen, 'maxsongfiles', songfilen)

                            movefile(fullfile(screenings(k).folder, screenings(k).name, birdname), append(fullfile(savedir, screenings(k).name), '_new'))
                        else
                            fprintf('someone already ran whisperseg on this data :) \n')
                        end
                    else
                        cd(fullfile(screenings(k).folder, screenings(k).name))
                        WhispSegScreenDir(cd, birdname, sex, 'maxcallfiles', callfilen, 'maxsongfiles', songfilen)

                        if ~exist(savedir)
                            mkdir(savedir)
                        end

                        if rerunflag == 1
                            movefile(fullfile(screenings(k).folder, screenings(k).name, birdname), fullfile(savedir, append(screenings(k).name), '-rerun'))
                        else
                            movefile(fullfile(screenings(k).folder, screenings(k).name, birdname), fullfile(savedir, screenings(k).name))
                        end
                    end
                end
            end
        end
    end
end