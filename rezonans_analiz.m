
if ~exist('out_saglikli', 'var') || ~exist('out', 'var')
    error('Lütfen "out_saglikli" ve "out" verilerinin yüklü olduğundan emin olun.');
end

t_sag = out_saglikli.veri_teker_deplasman.Time;
data_sag = out_saglikli.veri_teker_deplasman.Data;

t_inik = out.veri_teker_deplasman.Time;
data_inik = out.veri_teker_deplasman.Data;

fig = figure('Color', 'w', 'Position', [100, 100, 1200, 500], 'InvertHardcopy', 'off'); 

plot(t_sag, data_sag, 'Color', [0 0.4470 0.7410], 'LineWidth', 1.0); 
hold on;

plot(t_inik, data_inik, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1.0, 'LineStyle', '-');

zoom_start = 480; 
zoom_end = 520;

xlim([zoom_start zoom_end]);

idx_zoom = (t_sag >= zoom_start) & (t_sag <= zoom_end);
y_limit = max([max(abs(data_sag(idx_zoom))), max(abs(data_inik(idx_zoom)))]);
ylim([-y_limit*1.2, y_limit*1.5]); 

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


xlabel('Zaman (s)', 'FontWeight', 'bold', 'FontSize', 12, 'FontName', 'Times New Roman', 'Color', 'k');
ylabel('Tekerlek Deplasmanı (m)', 'FontWeight', 'bold', 'FontSize', 12, 'FontName', 'Times New Roman', 'Color', 'k');
title('Rezonans Testi (480-520 sn): Sağlıklı vs İnik Lastik', 'FontSize', 14, 'FontName', 'Times New Roman', 'FontWeight', 'bold', 'Color', 'k');


lgd = legend({'Sağlıklı Durum', 'İnik Lastik (Düşük Basınç)'}, ...
       'Location', 'northwest', 'FontSize', 11, 'EdgeColor', 'none');
lgd.Color = 'w';      
lgd.TextColor = 'k';  


exportgraphics(fig, 'Karsilastirma_Rezonans.png', 'Resolution', 300, 'BackgroundColor', 'w');