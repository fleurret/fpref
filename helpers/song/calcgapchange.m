function [nons, noffs] = calcgapchange(onsets, offsets, gapchange)

onsets = sort(onsets);
offsets = sort(offsets);

gaps = onsets(2:end) - offsets(1:end-1);
change = gaps*(gapchange/100);
newgaps = gaps + change;

% calculate new onset/offsets
syls = offsets - onsets;

nons = onsets(1);
noffs = offsets(1);

for i = 2:length(onsets)
    lastoffset = noffs(i-1);
    nons(i) = lastoffset + newgaps(i-1);
    noffs(i) = nons(i) + syls(i);
end

if any(nons < 0)
    oops = 1;
end
