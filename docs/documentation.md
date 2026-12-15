# Geome Explore – Dokumentacja projektu

## 1. Opis projektu

Geome Explore to aplikacja mobilna służąca do odkrywania miast na podstawie doświadczeń i opinii innych użytkowników.

Główną ideą projektu jest możliwość tworzenia tematycznych zbiorów miejsc w formie kolekcji przypominających playlisty. Autor może wybrać miasto, dodać miejsca w określonej kolejności oraz opisać swoje doświadczenia związane z każdym z nich. Kolekcje mogą zawierać zarówno rekomendacje, jak i negatywne opinie.

Pozostali użytkownicy mogą przeglądać i zapisywać takie zbiory, aby łatwiej planować zwiedzanie. Aplikacja ma stanowić alternatywę dla czasochłonnego wyszukiwania rekomendacji w mediach społecznościowych.

Wyszukiwanie i filtrowanie kolekcji według kategorii oraz dostępnego czasu pozwoli użytkownikowi znaleźć propozycje zwiedzania dopasowane do jego zainteresowań i możliwości czasowych.

## 2. Wymagania funkcjonalne

### 2.1. Konta użytkowników

- Rejestracja nowego użytkownika.
- Logowanie i wylogowywanie.
- Przeglądanie własnego profilu.
- Wyświetlanie opublikowanych i zapisanych kolekcji.

### 2.2. Tworzenie i zarządzanie kolekcjami

- Tworzenie nowej kolekcji przypisanej do wybranego miasta.
- Nadawanie kolekcji tytułu i kategorii.
- Dodawanie ogólnego opisu kolekcji.
- Dodawanie miejsc w określonej kolejności.
- Dodawanie własnych opisów i opinii do poszczególnych miejsc.
- Zmiana kolejności miejsc.
- Określanie szacowanego czasu potrzebnego na odwiedzenie miejsc.
- Edytowanie i usuwanie własnych kolekcji.
- Publikowanie kolekcji, aby były dostępne dla innych użytkowników.

Kolekcja nie musi przedstawiać wyłącznie rekomendowanych miejsc. Może zawierać również subiektywne opinie, porównania i negatywne doświadczenia.

### 2.3. Przeglądanie i zapisywanie kolekcji

- Przeglądanie kolekcji opublikowanych przez innych użytkowników.
- Wyświetlanie szczegółów kolekcji wraz z uporządkowaną listą miejsc, zdjęciami i opisami.
- Zapisywanie wybranych kolekcji na własnej liście zapisanych.
- Usuwanie kolekcji z listy zapisanych.
- Przechodzenie do informacji o miejscach powiązanych z kolekcją.

### 2.4. Miasta i miejsca

- Przeglądanie stron miast zawierających podstawowe informacje i powiązane kolekcje.
- Wyszukiwanie miejsc podczas tworzenia kolekcji oraz dodawanie nowych miejsc.
- Wyświetlanie podstawowych informacji o miejscu, np. nazwy i adresu.
- Powiązanie jednego miejsca z wieloma kolekcjami różnych użytkowników.

### 2.5. Wyszukiwanie i filtrowanie

- Wyszukiwanie kolekcji według miasta.
- Filtrowanie według kategorii.
- Filtrowanie według szacowanego czasu zwiedzania.
- Łączenie kilku kryteriów wyszukiwania.

W pierwszej wersji czas zwiedzania będzie wartością szacunkową przypisaną do kolekcji, bez automatycznego wyznaczania optymalnej trasy.

## 3. Funkcjonalności dodatkowe

Poniższe funkcje mogą zostać zrealizowane w zależności od dostępnego czasu:

- Oznaczanie odwiedzonych miast i miejsc.
- Wyświetlanie statystyk odwiedzonych miast i miejsc w profilu.
- Komentowanie kolekcji innych użytkowników.
- Integracja z Google Places API w celu wyszukiwania lokalizacji i pobierania ich danych.
- Prezentacja miejsc na mapie.

## 4. Wymagania niefunkcjonalne

- **Platforma:** aplikacja mobilna przeznaczona na system Android, rozwijana z wykorzystaniem Fluttera.
- **Przechowywanie danych:** centralna baza danych umożliwiająca synchronizację kolekcji i list zapisanych między urządzeniami.
- **Bezpieczeństwo:** uwierzytelnianie użytkowników oraz kontrola dostępu do danych na poziomie backendu (Row Level Security).
- **Komunikacja:** asynchroniczna wymiana danych między aplikacją a backendem.
- **Architektura:** oddzielenie interfejsu użytkownika od logiki aplikacji i warstwy dostępu do danych.

## 5. Projekt interfejsu użytkownika

### 5.1. Ekrany podstawowe

#### 5.1.1. Strona miasta (City – ekran główny)

Główny ekran aplikacji, dostępny również bez logowania.

- Nazwa, zdjęcie i krótki opis wybranego miasta.
- Możliwość wyszukania i zmiany miasta.
- Sekcja **Most saved** z kolekcjami najczęściej zapisywanymi przez użytkowników.
- Sekcja **Recently added** z karuzelą najnowszych kolekcji.
- Przeglądanie kolekcji według kategorii, z przejściem do ekranu Explore.
- Przejście do szczegółów kolekcji oraz do pełnej listy kolekcji dotyczących miasta.

Przy pierwszym uruchomieniu użytkownik wybiera miasto. Przy kolejnych uruchomieniach aplikacja wyświetla ostatnio wybrane miasto.

#### 5.1.2. Explore (wyszukiwanie kolekcji)

- Przeglądanie wszystkich publicznych kolekcji w formie siatki kart (dwie w rzędzie).
- Wyszukiwanie kolekcji według miasta.
- Filtrowanie według jednej lub kilku kategorii.
- Filtrowanie według maksymalnego dostępnego czasu zwiedzania.
- Łączenie kryteriów wyszukiwania.
- Sortowanie według liczby zapisów lub daty publikacji.
- Przejście do szczegółów wybranej kolekcji.

Ekran jest dostępny bez logowania. Wybranie kategorii na stronie miasta otwiera Explore z odpowiednim filtrem.

#### 5.1.3. Library (własne i zapisane kolekcje)

- Przełącznik **My collections / Saved** z liczbą kolekcji w każdej sekcji.
- **My collections** – kolekcje utworzone przez zalogowanego użytkownika.
- **Saved** – kolekcje zapisane przez zalogowanego użytkownika.
- Filtrowanie według miast, gdy kolekcje pochodzą z kilku miast.
- Przejście do szczegółów kolekcji.
- Możliwość usunięcia kolekcji z zapisanych.

Ekran wymaga zalogowania.

#### 5.1.4. Profil użytkownika (Profile)

- Podstawowe informacje o użytkowniku.
- Przejście do sekcji **My collections** w zakładce Library.
- Edycja nazwy użytkownika, zmiana hasła i bieżącego miasta.
- Możliwość wylogowania.

Dla niezalogowanego użytkownika zamiast profilu wyświetlana jest możliwość zalogowania lub rejestracji.

#### 5.1.5. Tworzenie i edycja kolekcji

Ekran umożliwiający:

- Wybór miasta, którego dotyczy kolekcja.
- Wprowadzenie tytułu.
- Wybór jednej lub kilku kategorii.
- Dodanie opcjonalnego opisu całej kolekcji.
- Wyszukiwanie i dodawanie miejsc w określonej kolejności.
- Dodawanie własnych opisów i opinii do poszczególnych miejsc.
- Zmianę kolejności dodanych miejsc i usuwanie ich z kolekcji.
- Określenie szacowanego czasu potrzebnego na odwiedzenie miejsc.
- Zapisanie i opublikowanie kolekcji.

Formularz otwiera się przyciskiem **+** w dolnym menu. Ten sam formularz jest wykorzystywany do edycji i usuwania istniejących kolekcji (przycisk edycji na stronie własnej kolekcji). Tworzenie i edycja są dostępne wyłącznie dla zalogowanych użytkowników.

#### 5.1.6. Szczegóły kolekcji

- Okładka, tytuł, kategorie i opis kolekcji.
- Informacje o autorze i mieście.
- Liczba miejsc i szacowany czas zwiedzania.
- Lista miejsc w kolejności określonej przez autora.
- Opisy i opinie przypisane do poszczególnych miejsc.
- Możliwość otwarcia wybranego miejsca w Google Maps.
- Możliwość zapisania kolekcji lub usunięcia jej z zapisanych.
- Przejście do strony miasta.

Przeglądanie kolekcji jest dostępne bez logowania. Zapisywanie wymaga zalogowania.

#### 5.1.7. Logowanie i rejestracja

- Formularz logowania do istniejącego konta.
- Formularz tworzenia nowego konta.
- Przechodzenie między logowaniem i rejestracją.

Konto nie jest wymagane do przeglądania publicznej zawartości. Logowanie jest wymagane przy tworzeniu i zapisywaniu kolekcji oraz korzystaniu z funkcji profilu.

### 5.2. Ekrany i funkcjonalności dodatkowe

#### 5.2.1. Szczegóły miejsca

- Nazwa, adres i podstawowe informacje o miejscu.
- Lista kolekcji, w których pojawia się dane miejsce.
- Możliwość otwarcia lokalizacji w Google Maps.

#### 5.2.2. Odwiedzone miejsca i miasta

- Oznaczanie miejsc i miast jako odwiedzonych.
- Przeglądanie listy odwiedzonych miejsc i miast.
- Wyświetlanie statystyk odwiedzonych miast i miejsc w profilu użytkownika.

#### 5.2.3. Komentarze

- Przeglądanie komentarzy pod kolekcjami.
- Dodawanie komentarzy przez zalogowanych użytkowników.
- Odpowiadanie na komentarze, z odpowiedziami zgrupowanymi pod komentarzem.
- Reagowanie na komentarze polubieniem.
- Edytowanie i usuwanie własnych komentarzy.

### 5.3. Nawigacja aplikacji

Dolne menu zawiera zakładki **City**, **Explore**, **Library** i **Profile** oraz wyróżniony przycisk **+** pośrodku, który otwiera formularz tworzenia kolekcji. Strona miasta jest ekranem głównym aplikacji. Własne i zapisane kolekcje znajdują się w zakładce **Library**, do której prowadzi również skrót z profilu.

Przeglądanie miast i publicznych kolekcji nie wymaga logowania. Ekrany logowania i rejestracji będą dostępne przy próbie wykonania czynności wymagającej uwierzytelnienia. Interfejs aplikacji będzie w języku angielskim.

### 5.4. Projekty graficzne

Przygotowano wspólną stylistykę interfejsu opartą na kroju pisma **Montserrat** oraz palecie kolorów: niebieski `#0054D2` (kolor główny), ciemnoniebieski `#1A418E`, jasnoniebieski `#E7EEFA`, tło `#FBFDFF` i kolor tekstu `#323232`. Kolory i style tekstu zostały zdefiniowane centralnie, aby zachować spójność kolejnych ekranów.

## 6. Architektura aplikacji

Aplikacja jest rozwijana we **Flutterze (Dart)**. Interfejs korzysta ze wspólnego motywu oraz podziału kodu na moduły odpowiadające funkcjom aplikacji. Do przechowywania danych wykorzystano **Supabase** z bazą **PostgreSQL**. Aplikacja komunikuje się z usługą przez bibliotekę `supabase_flutter`; konfiguracja połączenia jest wczytywana z pliku `.env`.

Aktualna struktura głównych plików i katalogów kodu aplikacji:

```text
lib/
├── main.dart
├── app/
│   ├── bootstrap.dart
│   ├── main_screen.dart
│   ├── splash_screen.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   └── app_theme.dart
│   └── widgets/
├── features/
│   ├── auth/
│   ├── city/
│   ├── collections/
│   ├── explore/
│   ├── posts/
│   └── profile/
└── shared/
    ├── formatting.dart
    └── widgets/
```

## 7. Model bazy danych

Model danych został utworzony w bazie **PostgreSQL** udostępnianej przez **Supabase**. Obejmuje jedenaście tabel aplikacyjnych:


- `profiles` – podstawowe dane profili użytkowników; uwierzytelnianie będzie obsługiwane przez Supabase Auth.
- `cities` – miasta wraz z opisami i zdjęciami.
- `places` – miejsca przypisane do miast.
- `posts` – kolekcje tworzone przez użytkowników, z tytułem, opisem i szacowanym czasem zwiedzania.
- `post_places` – miejsca należące do kolekcji, ich kolejność oraz opisy autora.
- `post_place_photos` – zdjęcia autora dodane do poszczególnych miejsc w kolekcji, wraz z ich kolejnością.
- `categories` – dostępne kategorie kolekcji.
- `post_categories` – powiązania kolekcji z kategoriami (relacja wiele do wielu).
- `saved_posts` – kolekcje zapisane przez użytkowników.
- `post_comments` – komentarze użytkowników pod kolekcjami oraz odpowiedzi na nie.
- `post_comment_likes` – polubienia komentarzy.

W bazie danych i w kodzie kolekcja nazywana jest postem (`post`). Tabela `post_places` pozwala umieszczać to samo miejsce w różnych kolekcjach, zachowując osobną kolejność i opis. Popularność kolekcji będzie ustalana na podstawie liczby zapisów w `saved_posts`, bez osobnego systemu rekomendacji.

**Supabase Auth** zapewnia obsługę kont i uwierzytelniania użytkowników. Dane logowania są przechowywane w systemie uwierzytelniania Supabase, natomiast tabela `profiles` zawiera dane profilu aplikacyjnego i jest powiązana z kontem użytkownika. Dostęp do danych jest kontrolowany za pomocą uprawnień PostgreSQL i polityk **Row Level Security (RLS)**, które pozwalają rozróżnić operacje dostępne publicznie i wymagające zalogowania.

![Wstępny model bazy danych Geome Explore](images/database-model.png)

*Rysunek 1. Wstępny diagram relacji bazy danych Geome Explore.*

### 7.1. Uprawnienia do tabeli `saved_posts`

Zapisywanie kolekcji wymagało nadania roli `authenticated` uprawnień do tabeli `saved_posts` oraz włączenia dla niej RLS. Polityki ograniczają odczyt, dodawanie i usuwanie rekordów do zapisów zalogowanego użytkownika (`auth.uid() = user_id`).

```sql
grant select, insert, delete on public.saved_posts to authenticated;

alter table public.saved_posts enable row level security;

create policy "saved_posts_select_own" on public.saved_posts
  for select to authenticated using (auth.uid() = user_id);

create policy "saved_posts_insert_own" on public.saved_posts
  for insert to authenticated with check (auth.uid() = user_id);

create policy "saved_posts_delete_own" on public.saved_posts
  for delete to authenticated using (auth.uid() = user_id);
```


## 8. Implementacja

## 9. Testowanie

## 10. Podsumowanie

*Do uzupełnienia po zakończeniu projektu – osiągnięte rezultaty, ograniczenia i możliwości dalszego rozwoju.*
