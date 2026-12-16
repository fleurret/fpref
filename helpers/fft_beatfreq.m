function [pks, amps, GOF] = fft_beatfreq(onsets, offsets, res)

% modified from FFT code provided in Burchardt and
% Knornschild 2020
% offsets/onsets: in ms
% res: time resolution in ms

dsonsets = round(onsets/res) + 1; % in case any onsets are close to 0

if any(dsonsets < 1)
    oops = 1;
end

binary = zeros(1, round(offsets(end)/res) + 1);
binary(dsonsets) = 1;

X = binary(dsonsets(1):dsonsets(end)); % X is defined as the binary sequence between the first 1 and the last 1 in the sequence
L = length(X);  % L is the actual length of X from first onset to last onset, with deleted zeros at beginning and end
 
fftX = 1/L*fftshift(fft(X,L)); % N-point complex DFT
df = (1000/res)/L; % frequency resolution
sampleIndex = -L/2:L/2-1; % ordered index for FFT plot
f = sampleIndex*df; % x-axis index converted to ordered frequencies

[~, ~, t, ~] = isoutlier(abs(fftX), 'median'); % only significant peaks

[~,lc1] = findpeaks(abs(fftX),'SortStr','descend', 'MinPeakHeight', t); % finds highest peaks
% highest peak in this is somewhere real close to 0 Hz -> Nyquist Frequency

if length(lc1) == 1
    pks = [];
    amps = [];
    GOF = [];
else
    P1peakP = fftX(lc1); % Amplitude of peaks
    P1peakFreq = f(lc1); % frequency of peaks

    if P1peakFreq(1,1) ~=0 % account for shift in zero-bin component
        P1peakFreq(1,:) = P1peakFreq - P1peakFreq(1,1); % gets shifted back to 0 here
    else
        P1peakFreq(1,:) = P1peakFreq;
    end

    pks = round(abs(P1peakFreq), 5);
    amps = round(abs(P1peakP), 5);
    a0 = amps(1);

    pks = pks(2:2:end);
    amps = amps(2:2:end);
    GOF = [];

    for n = 1:length(amps)

        % goodness of fit (GOF) value,
        % we divide the amplitude of the second highest
        % peak by the amplitude of the Nyquist Frequency which serves as an internal
        % standard for what the maximum amplitude could actually be in the signal
        % version 2, normalize peak 2 for number of samples

        GOF(n) = amps(n)/(L*a0);
    end
end