% DİKKAT: Bu kodu çalıştırmadan önce 'yol_clean.m' dosyasını çalıştırdığından 
% ve 't' ile 'yol_konum' değişkenlerinin Workspace'te olduğundan emin ol.

fig = figure('Color', 'w', 'Position', [100, 100, 1200, 500]); 

% .mat dosyası yerine workspace'teki t ve yol_konum değişkenlerini çizdiriyoruz
plot(t, yol_konum, 'Color', [0 0.4470 0.7410], 'LineWidth', 1.1);

ax = gca;
ax.Color = 'w';             
ax.FontName = 'Times New Roman';
ax.FontSize = 12;
ax.XColor = 'k';             
ax.YColor = 'k';
ax.LineWidth = 1.0; 
ax.GridAlpha = 0.15; 
ax.Box = 'on';             

grid on;     
grid minor;  

% Tüm 800 saniyelik senaryoyu görebilmek için 800 olarak güncellendi
xlim([0 800]); 
ylim([min(yol_konum)*1.1 max(yol_konum)*1.1]); 

xlabel('Zaman (s)', 'FontWeight', 'bold', 'FontSize', 12, 'FontName', 'Times New Roman', 'Color', 'k');
ylabel('Yol Genliği (m)', 'FontWeight', 'bold', 'FontSize', 12, 'FontName', 'Times New Roman', 'Color', 'k');
title('Simülasyon İçin Oluşturulan Yol Profili', 'FontSize', 14, 'FontName', 'Times New Roman', 'Color', 'k', 'FontWeight', 'bold');

% Resmi kaydet
exportgraphics(fig, 'Yol_Sinyali_Rapor.png', 'Resolution', 300);

fprintf('Grafik başarıyla kaydedildi: Yol_Sinyali_Rapor.png\n');