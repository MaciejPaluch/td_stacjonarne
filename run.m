clear; clc; close all;

%% ===== KONFIGURACJA (WPISZ TUTAJ DANE Z ZADANIA) =====
plik         = 'plik.txt';   % nazwa pliku wejściowego
czy_ascii    = true;         % true dla 2a/2b (textread), false dla 2c (readmatrix)
przesuniecie = 48;           % odejmowana wartość ASCII (np. 48 dla '0', 65 dla 'A', 0 dla liczb)
bity_na_znak = 3;            % ile bitów zajmuje 1 znak (3 -> <0;7>, 6 -> <0;63>, 2 -> <0;3>)
SNR          = 0:1:30;       % zakres SNR [dB]
modulacje    = [8, 2, 64];   % 3 wartości M dla QAM po kolei
%% =====================================================

% Wczytanie danych zależnie od typu pliku
if czy_ascii
    tablica = textread(plik, '%s');
    dane = double(cell2mat(tablica)) - przesuniecie;
else
    dane = readmatrix(plik) - przesuniecie;
end

% Symulacja dla wszystkich 3 modulacji
err1 = symuluj_qam(dane, SNR, bity_na_znak, modulacje(1));
err2 = symuluj_qam(dane, SNR, bity_na_znak, modulacje(2));
err3 = symuluj_qam(dane, SNR, bity_na_znak, modulacje(3));

% Automatyczne etykiety do legendy
etykiety = cell(1, 3);
for j = 1:3
    k = log2(modulacje(j));
    if k == bity_na_znak
        opis = '1 znak / 1 symbol';
    elseif k < bity_na_znak
        opis = sprintf('1 znak / %g symb.', bity_na_znak / k);
    else
        opis = sprintf('%g znaki / 1 symbol', k / bity_na_znak);
    end
    etykiety{j} = sprintf('%d-QAM (%s)', modulacje(j), opis);
end

% Wykres w skali liniowej
figure('Color', 'w');
plot(SNR, err1, '-s', 'Color', '#0072BD', 'LineWidth', 1.5, 'MarkerSize', 5);
hold on;
plot(SNR, err2, '-o', 'Color', '#2CA02C', 'LineWidth', 1.5, 'MarkerSize', 5);
plot(SNR, err3, '-^', 'Color', '#D95319', 'LineWidth', 1.5, 'MarkerSize', 5);
grid on;

xlabel('SNR [dB]');
ylabel('Średnia stopa błędów znaków');
title(sprintf('Porównanie stopy błędów: %d-QAM, %d-QAM, %d-QAM', ...
      modulacje(1), modulacje(2), modulacje(3)));
legend(etykiety, 'Location', 'northeast');
ylim([0 1]);