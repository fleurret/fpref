function d = getdirs(filedir)

d = dir(filedir);
d = d(~ismember({d.name},{'.','..'}));
d = d([d.isdir]);
