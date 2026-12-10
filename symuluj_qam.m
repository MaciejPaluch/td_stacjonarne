function err = symuluj_qam(dane, SNR, bity_na_znak, M)
    vec = dane(:);
    err = zeros(size(SNR));
    k = log2(M); % liczba bitów przenoszona przez 1 symbol QAM

    % 1. Zamiana wszystkich znaków na jeden ciąg bitów (0 i 1)
    bity_mat = dec2bin(vec, bity_na_znak) - '0';
    bity_tx = bity_mat';
    bity_tx = bity_tx(:);

    % 2. Dopełnienie zerami, jeśli liczba bitów nie dzieli się przez k
    reszta = mod(length(bity_tx), k);
    if reszta ~= 0
        bity_pad = [bity_tx; zeros(k - reszta, 1)];
    else
        bity_pad = bity_tx;
    end

    % 3. Grupowanie bitów po k sztuk w symbole z zakresu <0; M-1>
    sym_bity = reshape(bity_pad, k, [])';
    wagi_k = (2.^(k-1:-1:0))';
    sym_tx = sym_bity * wagi_k;

    % 4. Modulacja QAM
    tx = qammod(sym_tx, M);

    % 5. Przesłanie przez kanał AWGN i dekodowanie dla każdego SNR
    wagi_znak = (2.^(bity_na_znak-1:-1:0))';
    for i = 1:length(SNR)
        rx = awgn(tx, SNR(i), 'measured');
        sym_rx = qamdemod(rx, M);

        % Rozbicie odebranych symboli z powrotem na bity
        bity_rx_mat = dec2bin(sym_rx, k) - '0';
        bity_rx = bity_rx_mat';
        bity_rx = bity_rx(:);
        bity_rx = bity_rx(1:length(bity_tx)); % odcięcie ewentualnych zer dopełniających

        % Złożenie bitów z powrotem w znaki
        znak_bity = reshape(bity_rx, bity_na_znak, [])';
        vec_rx = znak_bity * wagi_znak;

        err(i) = mean(vec ~= vec_rx);
    end
end