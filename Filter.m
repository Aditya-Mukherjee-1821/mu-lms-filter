clear; close all; clc;

% Parameters
fs = 16000;
N = 5*fs;
M = 128;
alpha = 0.1;             
eps_reg = 1e-6;

% Generate "speech" signal (synthetic)
t = (0:N-1)'/fs;
speech = sin(2*pi*300*t) + 0.5*sin(2*pi*600*t);

% Generate pump noise
pump_noise = 0.8*sin(2*pi*50*t) + 0.3*randn(N,1);

% Primary mic: speech + noise
d = speech + pump_noise;   % desired input

% Reference mic: noise reference (correlated with pump)
x = filter([1 0.5 0.2],1,pump_noise);

% Adaptive filtering (Normalized LMS)
w = zeros(M,1);
y = zeros(N,1);
e = zeros(N,1);

for n = M:N
    xn = x(n:-1:n-M+1);                % reference vector
    y(n) = w.'*xn;                     % filter output
    e(n) = d(n) - y(n);                % error = speech estimate
    w = w + (alpha/(eps_reg+xn.'*xn))*xn*e(n); % NLMS update
end

% Results
figure;
subplot(3,1,1); plot(t,d); title('Noisy Speech (Mic Input)'); xlabel('Time (s)');
subplot(3,1,2); plot(t,e); title('Cleaned Speech (Output)'); xlabel('Time (s)');
subplot(3,1,3); plot(t,speech); title('Original Speech (Reference)'); xlabel('Time (s)');

figure;
spectrogram(d,256,200,256,fs,'yaxis'); title('Noisy Speech (Spectrogram)');
figure;
spectrogram(e,256,200,256,fs,'yaxis'); title('Cleaned Speech (Spectrogram)');

%% Performance metric: ERLE
ERLE = 10*log10(sum(d.^2)/sum(e.^2));
fprintf('Estimated ERLE (dB) = %.2f\n',ERLE);

% (Optional) Play audio
sound(d,fs); pause(6);
sound(e,fs);
