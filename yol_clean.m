clc; clear; close all;

dt = 0.001; 
T_final = 800; % Hem verimli hem yeterince uzun
t = 0:dt:T_final;

% 1. TEMEL YOL (BASE EXCITATION) - Asla 0 olmaz, amortisör hep çalışır
rng(42); 
white_noise = randn(size(t));
fc = 2; 
[b, a] = butter(2, fc/(1/(2*dt))); 
base_road = filter(b, a, white_noise);
base_road = base_road - mean(base_road); 
% Hafif pürüzlü sürekli asfalt (Maksimum +- 1.5 cm)
base_road = 0.015 * (base_road / max(abs(base_road))); 

% Yolumuzu temel asfalt ile başlatıyoruz
yol_konum = base_road;

% 2. PARKE TAŞI (100 - 250 sn) - Hocanın favorisi
idx_cobble = (t >= 100) & (t <= 250);
% Asfaltın ÜZERİNE parke taşı titreşimi ekliyoruz
yol_konum(idx_cobble) = yol_konum(idx_cobble) + 0.015 * sin(2*pi*10*t(idx_cobble)); 

% 3. ŞEHİR İÇİ ÇUKURLAR (300 - 450 sn)
% Amortisörün nefes alması için 25 saniyede bir çukur (Uykuya dalmaya fırsat yok)
pothole_times = 310:25:440; 
for i = 1:length(pothole_times)
    t_start = pothole_times(i);
    duration = 0.6; 
    idx_pothole = (t >= t_start) & (t <= t_start + duration);
    yol_konum(idx_pothole) = yol_konum(idx_pothole) - 0.08 * sin(pi*(t(idx_pothole)-t_start)/duration);
end

% 4. TRAFİK KASİSLERİ (500 - 700 sn)
% 30 saniyede bir kasis
bump_centers = 520:30:680; 
for i = 1:length(bump_centers)
    ct = bump_centers(i);
    idx_bump = (t >= ct-1) & (t <= ct+1); 
    yol_konum(idx_bump) = yol_konum(idx_bump) + 0.10 * (1 - cos(2*pi*(t(idx_bump)-(ct-1))/2)) / 2;
end

% Kapanış (700 - 800 sn) tekrar sadece pürüzlü asfalt ile yapılıyor.

% --- SİMÜLASYON GİRDİSİ (HIZ) ---
yol_hiz = gradient(yol_konum) ./ dt;

ts_hiz_clean = timeseries(yol_hiz, t);
ts_hiz_clean.Name = 'Yol Senaryosu';

ds_clean = Simulink.SimulationData.Dataset;
ds_clean = ds_clean.addElement(ts_hiz_clean);

save('yol_senaryosu_800.mat', 'ds_clean');

% --- GÖRSELLEŞTİRME ---
figure; 
plot(t, yol_konum); 
xlim([0 T_final]); 
title('Akıllı Hibrit Yol Profili (Sürekli Asfalt + Spesifik Engeller)'); 
xlabel('Zaman (s)'); ylabel('Yol Genliği (m)'); grid on;