clc;
clear;

%% Verileri yukle
fprintf('-------------------------------------------------------------------\n');
fprintf('Her veri setinde sutunlar su yapida olmalidir:\n');
fprintf('| zaman | sensor verisi | zaman | sensor verisi | ... |\n');
fprintf('-------------------------------------------------------------------\n');

% Toplam durum sayisi:
durum_sayisi = input('Toplam hatasiz ve hatali durum sayisini minimum 2 olacak sekilde giriniz: ');

if durum_sayisi < 2 || durum_sayisi ~= floor(durum_sayisi)
    error('Durum sayisi minimum 2 olan bir tam sayi olmalidir.');
end

veri_setleri  = cell(1, durum_sayisi);
dosya_isimleri = cell(1, durum_sayisi);

for i = 1:durum_sayisi

    if i == 1
        dosya_adi = input('Hatasiz veri setinin adini giriniz: ', 's');
    else
        dosya_adi = input(sprintf('%d. hatali veri setinin adini giriniz: ', i-1), 's');
    end

    % Kullanici .mat yazmazsa otomatik ekle
    if ~endsWith(dosya_adi, '.mat')
        dosya_adi = [dosya_adi '.mat'];
    end

    dosya_isimleri{i} = dosya_adi;

    % .mat dosyasini yukle
    temp = load(dosya_adi);

    % Dosya icindeki ilk degiskeni al
    fn = fieldnames(temp);
    veri_setleri{i} = temp.(fn{1});
end

%% Kullanici girdileri
fs = input('Ornekleme frekansini Hertz cinsinden giriniz: ');

if fs <= 0
    error('Ornekleme frekansi 0''dan buyuk olmalidir.');
end

satir_sayisi = input('Her veri setinden alinacak toplam ornek sayisini giriniz: ');
baslangic_satiri = input('Veri setlerinin kacinci satirdan baslamasini istiyorsunuz?: ');
sutun_sayisi = input('Her veri setindeki toplam sutun sayisini sensor basina iki sutun olacak sekilde giriniz: ');

fprintf('Her bir veri setindeki sutun sayilari birbirine esit olmalidir.\n');

if baslangic_satiri < 1 || baslangic_satiri ~= floor(baslangic_satiri)
    error('Baslangic satiri 1 veya daha buyuk bir tam sayi olmalidir.');
end

if satir_sayisi <= 0 || satir_sayisi ~= floor(satir_sayisi)
    error('Satir sayisi pozitif bir tam sayi olmalidir.');
end

if mod(sutun_sayisi, 2) ~= 0
    error('Toplam sutun sayisi cift olmalidir. Her sensor icin 1 zaman + 1 veri sutunu gerekir.');
end

sensor_sayisi = sutun_sayisi / 2;
fprintf('Algilanan sensor sayisi = %d\n', sensor_sayisi);

% Tum veri setleri girilen sutun sayisiyla uyumlu mu?
for i = 1:durum_sayisi
    if size(veri_setleri{i}, 2) ~= sutun_sayisi
        error('%d. veri setinin sutun sayisi (%d), girilen sutun sayisi (%d) ile uyusmuyor.', ...
              i, size(veri_setleri{i}, 2), sutun_sayisi);
    end
end

%% Filtre secimi
filtre_uygula = input('Filtre uygulansin mi? Evet=1, Hayir=0: ');

if ~(filtre_uygula == 0 || filtre_uygula == 1)
    error('Filtre secimi sadece 1 veya 0 olmalidir. Evet=1, Hayir=0.');
end

if filtre_uygula == 1
    fc = input('Alcak geciren filtre kesim frekansini Hertz cinsinden giriniz: ');

    if fc <= 0 || fc >= fs/2
        error('Kesim frekansi 0 < fc < fs/2 sartini saglamalidir.');
    end
else
    fc = NaN;
    disp('Filtre uygulanmayacak. Ham genlik verisi kullanilacak.');
end

% Pencere suresi
pencere_suresi = input('Pencere suresini minimum 1 saniye olacak sekilde giriniz: ');

if pencere_suresi < 1
    error('Pencere suresi minimum 1 saniye olmalidir.');
end

% Overlap orani
% 0 girilirse pencereler arasi bindirme olmaz.
overlap = input('Overlap oranini yuzde olarak giriniz (0-99): ');

if overlap < 0 || overlap >= 100
    error('Overlap degeri 0 ile 99 arasinda olmalidir.');
end

%% Pencere parametreleri
N = round(pencere_suresi * fs);      % pencere uzunlugu, ornek sayisi
H = round(N * (1 - overlap/100));    % kayma miktari, hop size

if N < 2
    error('Pencere uzunlugu en az 2 ornek olmalidir. fs ve pencere_suresi degerlerini kontrol edin.');
end

if H <= 0
    error('Kayma miktari 0 veya negatif olamaz. Overlap degerini kontrol edin.');
end

K = floor((satir_sayisi - N) / H) + 1;

if K <= 0
    error('Girilen pencere suresi veri uzunlugundan buyuk. Daha kucuk pencere suresi girin.');
end

% Pencereleri olusturmak icin gerekli minimum ornek sayisi
Son_indis = (K - 1) * H + N;

fprintf('-------------------------------------------------------------------\n');
fprintf('Baslangic satiri = %d\n', baslangic_satiri);
fprintf('Pencere suresi = %.6f saniye\n', pencere_suresi);
fprintf('Pencere uzunlugu N = %d ornek\n', N);
fprintf('Secilen baslangictan itibaren alinacak satir sayisi = %d\n', satir_sayisi);
fprintf('Pencereleme icin gerekli minimum satir sayisi = %d\n', Son_indis);

if filtre_uygula == 1
    fprintf('Filtre durumu = AKTIF, low-pass fc = %.6f Hz\n', fc);
else
    fprintf('Filtre durumu = PASIF, ham genlik kullaniliyor\n');
end

fprintf('-------------------------------------------------------------------\n');
fprintf('| Overlap (%%) | Kayma H (ornek) | Pencere sayisi K |\n');
fprintf('-----------------------------------------------------\n');
fprintf('|    %6.2f   |    %10d   |    %10d    |\n', overlap, H, K);
fprintf('-----------------------------------------------------\n');

%% Veri yeterlilik kontrolu
bitis_satiri = baslangic_satiri + satir_sayisi - 1;

for i = 1:durum_sayisi
    mevcut_satir = size(veri_setleri{i}, 1);

    if mevcut_satir < bitis_satiri
        error(['UYARI: %s veri setinde yeterli veri yok.\n' ...
               'Secilen baslangic satiri: %d\n' ...
               'Istenen toplam satir sayisi: %d\n' ...
               'Gerekli son satir: %d\n' ...
               'Mevcut toplam satir: %d\n' ...
               'Lutfen daha kucuk bir baslangic satiri veya daha az satir sayisi girin.'], ...
               dosya_isimleri{i}, baslangic_satiri, satir_sayisi, bitis_satiri, mevcut_satir);
    end
end

disp('Tum veri setlerinde secilen baslangic satirindan itibaren yeterli veri mevcut.');

%% Verileri secilen satir araligina gore al ve zaman sutunlarini sifirla

matall = [];

for i = 1:durum_sayisi

    % Secilen satir araligini al
    veri_setleri{i} = veri_setleri{i}(baslangic_satiri:bitis_satiri, :);

    % Her sensorun zaman sutununu kendi ilk degerine gore sifirla
    for s = 1:sensor_sayisi
        zaman_sutunu = 2*s - 1;
        ilk_zaman = veri_setleri{i}(1, zaman_sutunu);
        veri_setleri{i}(:, zaman_sutunu) = veri_setleri{i}(:, zaman_sutunu) - ilk_zaman;
    end

    % Tum durumlari yatayda birlestir
    matall = [matall, veri_setleri{i}]; 
end

% 3 boyutlu veri yapisi:
dmatall = reshape(matall, [satir_sayisi, sutun_sayisi, durum_sayisi]);

% Fault code: ilk veri seti 0, sonraki veri setleri 1, 2, 3 ...
faultcode = (0:durum_sayisi-1)';

%% Ensemble table olusturma
ensemble_table_tum = table();

for idx = 1:durum_sayisi

    ensemble_table = table();

    for idy = 1:K

        baslangic = 1 + (idy - 1) * H;
        bitis     = baslangic + N - 1;

        sensor_hucreleri = cell(1, sensor_sayisi);
        degisken_isimleri = cell(1, sensor_sayisi + 1);

        for s = 1:sensor_sayisi

            zaman_sutunu = 2*s - 1;
            veri_sutunu  = 2*s;

            Sensor_temp = dmatall(baslangic:bitis, [zaman_sutunu veri_sutunu], idx);

            sensor_adi = sprintf('Sensor_%d', s);

            % Ham zaman ve ham genlik verisi
            t_raw = Sensor_temp(:, 1);
            x_raw = Sensor_temp(:, 2);

            % Gecersiz satirlari temizle
            valid = isfinite(t_raw) & isfinite(x_raw);
            t_raw = t_raw(valid);
            x_raw = x_raw(valid);

            if numel(x_raw) < 2
                error('%s icin yeterli gecerli veri yok. Pencere: %d, durum: %d', sensor_adi, idy, idx);
            end

            % Tekrarli zamanlar varsa ayni satirlarin tekrar etmesini engelle
            [~, ia] = unique(t_raw, 'stable');
            t_raw = t_raw(ia);
            x_raw = x_raw(ia);

            if numel(x_raw) < 2
                error('%s icin benzersiz ornek sayisi yetersiz. Pencere: %d, durum: %d', sensor_adi, idy, idx);
            end

            % Ham zaman ekseni sadece kontrol amaciyla kullanilir.
            % Nihai timetable zaman ekseni icin t_raw kullanilmaz.
            if any(diff(t_raw) <= 0)
                error('%s icin zaman ekseni artan degil. Pencere: %d, durum: %d', sensor_adi, idy, idx);
            end

            % ============================================================
            % KRITIK BOLUM
            % ============================================================
            % 1) Interpolasyon YOK.
            % 2) Filtre secimi kullaniciya bagli.
            % 3) Nihai zaman ekseni fs'e gore duzenli uretilir.
            % ============================================================

            if filtre_uygula == 1
                x_out = lowpass(x_raw, fc, fs, "ImpulseResponse", "iir");
            else
                x_out = x_raw;
            end

            % Pencerenin veri seti icindeki konumunu koruyan duzenli zaman ekseni
            % 1. pencere: 0, 1/fs, 2/fs, ...
            % 2. pencere, overlap=0 ise: 1, 1+1/fs, 1+2/fs, ...
            t_uniform = ((baslangic - 1) + (0:numel(x_out)-1)') / fs;

            % Eger her pencere kendi icinde 0'dan baslasin istersen,
            % yukaridaki t_uniform satiri yerine asagidaki satiri kullan:
            % t_uniform = (0:numel(x_out)-1)' / fs;

            Sensor_tt = array2timetable( ...
                x_out, ...
                'RowTimes', seconds(t_uniform), ...
                'VariableNames', {sensor_adi});

            sensor_hucreleri{s} = {Sensor_tt};
            degisken_isimleri{s} = sensor_adi;
        end

        degisken_isimleri{end} = 'FaultCode';

        member = table(sensor_hucreleri{:}, faultcode(idx), ...
            'VariableNames', degisken_isimleri);

        ensemble_table(idy, :) = member;
    end

    satir_baslangic = (idx - 1) * K + 1;
    satir_bitis     = idx * K;

    ensemble_table_tum(satir_baslangic:satir_bitis, :) = ensemble_table(:, :);
end

%% Zaman kontrol blogu
disp(' ');
disp('================ ZAMAN KONTROLU ================');

for idx = 1:durum_sayisi

    satir_baslangic = (idx - 1) * K + 1;
    satir_bitis     = idx * K;

    fprintf('\nFaultCode = %d\n', faultcode(idx));
    fprintf('Bu fault code icin toplam pencere sayisi = %d\n', K);

    for s = 1:sensor_sayisi

        sensor_adi = sprintf('Sensor_%d', s);

        tt_ilk = ensemble_table_tum{satir_baslangic, sensor_adi}{1};
        t_ilk_bas = seconds(tt_ilk.Properties.RowTimes(1));
        t_ilk_bit = seconds(tt_ilk.Properties.RowTimes(end));

        tt_son = ensemble_table_tum{satir_bitis, sensor_adi}{1};
        t_son_bas = seconds(tt_son.Properties.RowTimes(1));
        t_son_bit = seconds(tt_son.Properties.RowTimes(end));

        fprintf('%s:\n', sensor_adi);
        fprintf('   Ilk pencere   : %.6f s  -->  %.6f s\n', t_ilk_bas, t_ilk_bit);
        fprintf('   Son pencere   : %.6f s  -->  %.6f s\n', t_son_bas, t_son_bit);
    end
end

disp('===============================================');

%% Filtre ve zaman ekseni dogrulama blogu
% Bu blok ilk durum, ilk pencere, ilk sensor icin kontrol yapar.
% Amac:
% - Zaman adiminin fs'e gore duzenli oldugunu gormek
% - Filtre pasifse ensemble genliginin ham N1 genligiyle ayni oldugunu gormek
% - Filtre aktifse ensemble genliginin filtrelenmis oldugunu gormek

if height(ensemble_table_tum) >= 1

    tt_kontrol = ensemble_table_tum{1, 'Sensor_1'}{1};
    t_kontrol = seconds(tt_kontrol.Properties.RowTimes);
    x_kontrol = tt_kontrol.Sensor_1;

    dt_kontrol = diff(t_kontrol);

    fprintf('\n================ ILK SENSOR KONTROLU ================\n');
    fprintf('Ideal zaman adimi 1/fs      = %.12g s\n', 1/fs);
    fprintf('Timetable ortalama dt       = %.12g s\n', mean(dt_kontrol));
    fprintf('Timetable maksimum dt sapma = %.12g s\n', max(abs(dt_kontrol - 1/fs)));
    fprintf('Ilk sensor ilk pencere ornek sayisi = %d\n', numel(x_kontrol));

    % Ilk sensor icin ham veriyle ensemble cikisini karsilastir
    % Bu kontrol sadece ilk dosya degiskeni N1 olarak workspace'te varsa calisir.
    if exist('N1', 'var') == 1 && size(N1, 2) >= 2 && size(N1, 1) >= baslangic_satiri + numel(x_kontrol) - 1
        x_ham_karsilastirma = N1(baslangic_satiri:baslangic_satiri + numel(x_kontrol) - 1, 2);
        fprintf('N1 ham veri ile ensemble maksimum genlik farki = %.12g\n', max(abs(x_ham_karsilastirma - x_kontrol)));

        if filtre_uygula == 0
            fprintf('Filtre PASIF: Bu farkin 0 veya sayisal yuvarlama mertebesinde olmasi beklenir.\n');
        else
            fprintf('Filtre AKTIF: Bu farkin 0 olmamasi normaldir.\n');
        end
    else
        fprintf('N1 degiskeni workspace icinde bulunamadigi icin ham veri karsilastirmasi atlandi.\n');
    end

    fprintf('======================================================\n');
end

%% Sonuc
disp('Ensemble tablo basariyla olusturuldu.');
disp('Bu surumde interpolasyon yapilmamistir.');

if filtre_uygula == 1
    fprintf('Genlik verisi ham sira korunarak low-pass filtreden gecirilmistir. fc = %.6f Hz\n', fc);
else
    disp('Genlik verisi filtrelenmeden ham haliyle kullanilmistir.');
end

disp('Zaman ekseni fs degerine gore duzenli uretilmistir.');

disp(ensemble_table_tum(1:min(5, height(ensemble_table_tum)), :));
