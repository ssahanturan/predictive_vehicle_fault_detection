t = out.veri_deplasman.Time;
deplasman = out.veri_deplasman.Data;
hiz = out.veri_hiz.Data;
ivme = out.veri_ivme.Data;
teker_deplasman = out.veri_teker_deplasman.Data;
sd = 'Şasi Deplasmanı (m)';
sh = 'Şasi Hızı (m/s)';
si = 'Şasi İvmesi (m/s^2)';
td = 'Tekerlek Deplasmanı (m)';
fig = figure('Color', 'w');

plot(t, ivme, 'color', [0.1, 0.5, 0.1], 'LineWidth', 0.5);

ax = gca;             
ax.Color = 'w';      
ax.XColor = 'k';      
ax.YColor = 'k';     
ax.GridColor = 'k';   
ax.GridAlpha = 0.15;  

xlabel('Zaman (s)', 'FontSize', 12, 'FontName', 'Times New Roman', 'FontWeight', 'bold', 'Color', 'k');
ylabel(si, 'FontSize', 12, 'FontName', 'Times New Roman', 'FontWeight', 'bold', 'Color', 'k');
title('Yol Girişine Karşı Araç Şasi Hareketi', 'FontSize', 14, 'FontName', 'Times New Roman', 'Color', 'k');

grid on;
grid minor;
xlim([0 600]);

lgd = legend({'Sert Yay'}, 'Location', 'best');
set(lgd, 'FontSize', 10, 'Color', 'w', 'TextColor', 'k');

exportgraphics(fig, 'S_sasi_ivme.png', 'Resolution', 300);