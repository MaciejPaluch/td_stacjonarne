# Poradnik: Uniwersalny szkielet symulacji QAM (MATLAB)

Ten zestaw plików pozwala w kilka sekund rozwiązać dowolny wariant zadania z modulacji QAM (zarówno dla plików tekstowych ASCII, jak i gotowych liczb oddzielonych przecinkami) oraz wygenerować czytelny wykres w skali liniowej.

## 1. Co musi być w jednym folderze?

W katalogu roboczym MATLAB-a umieść:

1. `run.m` – główny skrypt (jedyny plik, w którym zmieniasz ustawienia).
2. `symuluj_qam.m` – uniwersalna funkcja symulująca (nie trzeba jej edytować).
3. Plik z danymi wejściowymi (np. `plik.txt` lub `input.txt`).

*(Uwaga: Do działania funkcji `qammod`, `qamdemod` oraz `awgn` wymagany jest dodatek **Communications Toolbox**).*

## 2. Jak skonfigurować `run.m` krok po kroku?

Otwórz plik `run.m` i uzupełnij wyłącznie blok **KONFIGURACJA** na samej górze:

* **`plik`** – dokładna nazwa pliku z danymi w apostrofach, np. `'plik.txt'` albo `'input.txt'`.
* **`czy_ascii`** – sposób wczytania pliku:
  * `true` – gdy w pliku są słowa/ciągi znaków bez przecinków (jak w Lab 2a i 2b).
  * `false` – gdy w pliku są gotowe liczby oddzielone przecinkami lub spacjami (jak w Lab 2c).
* **`przesuniecie`** – liczba odejmowana od wczytanych danych, aby sprowadzić je do zera (np. `48` dla cyfr `'0'–'7'`, `65` dla liter `'A'–'z'`, `0` dla gotowych liczb od zera).
* **`bity_na_znak`** – ile bitów potrzeba do zapisania jednego znaku po przesunięciu (np. `2` dla zakresu $\langle 0; 3 \rangle$, `3` dla $\langle 0; 7 \rangle$, `6` dla $\langle 0; 63 \rangle$).
* **`SNR`** – wektor wartości SNR w dB w formacie `start:krok:koniec`, np. `0:1:30`.
* **`modulacje`** – trzy rzędy modulacji QAM w nawiasie kwadratowym, np. `[8, 2, 64]`.

## 3. Skąd dokładnie wziąć `przesuniecie`, `bity_na_znak` oraz `SNR`?

### 1) `przesuniecie`
To **najmniejsza wartość** występująca w pliku — odejmujesz ją po to, żeby dane zaczynały się od `0` (funkcja `qammod` wymaga liczb od `0` do $M-1$).

* **Plik tekstowy (ASCII, jak 2a/2b):** sprawdzasz kod ASCII najmniejszego znaku w pliku. Dla cyfr `'0'–'7'` kod znaku `'0'` to **48**, dla liter `'A'–'Z'` i `'a'–'z'` kod `'A'` to **65**, a gdyby były same małe litery `'a'–'z'`, kod `'a'` to **97**.
* **Plik z gotowymi liczbami (jak 2c):** jeśli liczby zaczynają się już od `0` (np. `0–3`), wpisujesz **0**. Gdyby zaczynały się np. od `1` (`1–4`), wpisałbyś `1`.

### 2) `bity_na_znak`
To **minimalna liczba bitów**, na której zmieszczą się wszystkie wartości po odjęciu przesunięcia, liczona ze wzoru $\lceil \log_2(\text{max} - \text{min} + 1) \rceil$. Zwykle podpowiada to też sama treść zadania (docelowy zakres w poleceniu):

| Zakres po przesunięciu | Liczba możliwych wartości | `bity_na_znak` |
| :--- | :--- | :--- |
| $\langle 0; 3 \rangle$ | 4 ($2^2$) | **2** |
| $\langle 0; 7 \rangle$ | 8 ($2^3$) | **3** |
| $\langle 0; 15 \rangle$ | 16 ($2^4$) | **4** |
| $\langle 0; 31 \rangle$ | 32 ($2^5$) | **5** |
| $\langle 0; 63 \rangle$ | 64 ($2^6$) | **6** |
| $\langle 0; 127 \rangle$ | 128 ($2^7$) | **7** |
| $\langle 0; 255 \rangle$ | 256 ($2^8$) | **8** |

*(Przykład: w zestawie 2b po odjęciu `65` zakres to `0–57`, czyli 58 wartości — nie mieści się na 5 bitach (max 31), więc wymaga **6 bitów**).*

### 3) `SNR` (`start:krok:koniec`)
Zakres osi poziomej w decybelach dobierasz sam tak, aby mieścił się w widełkach z polecenia (np. 0–40 dB lub 1–60 dB) i pokazywał zejście **największej** modulacji do zera bez długiego, pustego ogona na wykresie:

* **Start i krok:** niemal zawsze `0:1:...` albo `1:1:...`.
* **Koniec (zależny od najwyższego rzędu QAM w zadaniu):**
  * max 16-QAM $\rightarrow$ ok. `25`
  * max 64-QAM $\rightarrow$ ok. `30`
  * max 256-QAM $\rightarrow$ ok. `36`
  * max 1024-QAM $\rightarrow$ ok. `42`
  * max 4096-QAM $\rightarrow$ ok. `50`

Jeśli po uruchomieniu `run.m` najbardziej wysunięta w prawo krzywa nie dotyka jeszcze zera, zwiększ ostatnią liczbę; jeśli pół wykresu leży płasko na zerze, zmniejsz ją.

### Szybka komenda w konsoli MATLAB-a (gotowiec dla nowego pliku)
Gdy dostaniesz nowy plik, wklej jedną z poniższych par linijek w **Command Window**, a MATLAB sam wyliczy `przesuniecie` i `bity_na_znak`:

```matlab
% Jeśli plik zawiera znaki (ASCII):
x = double(cell2mat(textread('plik.txt', '%s')));
przesuniecie = min(x(:)), bity_na_znak = ceil(log2(max(x(:)) - min(x(:)) + 1))

% Jeśli plik zawiera gotowe liczby oddzielone przecinkami/spacjami:
x = readmatrix('input.txt');
przesuniecie = min(x(:)), bity_na_znak = ceil(log2(max(x(:)) - min(x(:)) + 1))
```

## 4. Ściągawka gotowych ustawień (Lab 2a, 2b, 2c)

| Wariant | `plik` | `czy_ascii` | `przesuniecie` | `bity_na_znak` | `SNR` | `modulacje` | 
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | 
| **Lab 2a** | `'plik.txt'` | `true` | `48` | `3` | `0:1:30` | `[8, 2, 64]` | 
| **Lab 2b** | `'plik.txt'` | `true` | `65` | `6` | `1:1:50` | `[64, 4, 4096]` | 
| **Lab 2c** | `'input.txt'` | `false` | `0` | `2` | `1:1:36` | `[4, 16, 256]` | 

## 5. Jak oddać wymagane 3 osobne pliki (`zad2a.m` / `zad21.m` itd.)?

Jeśli prowadzący wymaga osobnych plików dla każdej modulacji, utwórz trzy krótkie pliki wywołujące funkcję `symuluj_qam.m`. Przykład dla Lab 2a:

**`zad2a.m`:**

```matlab
function err = zad2a(dane, SNR)
    err = symuluj_qam(dane, SNR, 3, 8);
end
```

Analogicznie utwórz `zad2b.m` (z `M = 2`) oraz `zad2c.m` (z `M = 64`), a w `run.m` zamień wywołania `symuluj_qam(...)` na `zad2a(dane, SNR)`, `zad2b(dane, SNR)` i `zad2c(dane, SNR)`. Pamiętaj, aby w paczce do oddania dołączyć również plik `symuluj_qam.m`.

## 6. Szybkie poprawki i częste błędy

* **Krzywa na wykresie nie zdążyła spaść do zera:** Zwiększ górną granicę w zmiennej `SNR` (np. z `0:1:30` na `0:1:45`).
* **Błąd `File not found`:** Sprawdź, czy plik na dysku nie nazywa się np. `plik (1).txt` zamiast `plik.txt` oraz czy w MATLAB-ie masz otwarty właściwy folder (*Current Folder*).
* **Błąd funkcji `dec2bin` (wartości ujemne lub za duże):** Oznacza to źle dobrane `przesuniecie` (wynik po odjęciu jest mniejszy od zera) albo za małą wartość `bity_na_znak`. Użyj komend z punktu 3, aby sprawdzić właściwe wartości.
* **Zmiana kolorów wykresu:** W `run.m` zmień kody kolorów przy `'Color'` w funkcjach `plot` (np. `'#0072BD'`, `'#2CA02C'`, `'#D95319'` lub skróty `'b'`, `'g'`, `'r'`, `'k'`).