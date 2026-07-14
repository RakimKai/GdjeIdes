# GdjeIdes — Sistem preporuke (Recommender)

**Seminarski rad — Razvoj softvera II**
**Broj indeksa**: 170064

## 1. Opis implementacije

Sistem preporuke u GdjeIdes aplikaciji je **hibridni**, kombinuje dvije komplementarne tehnike:

### 1.1. Collaborative filtering (glavna metoda) — ML.NET Matrix Factorization

Za registrovane korisnike sa dovoljno interakcija, sistem gradi model preporuka koristeći **Microsoft.ML.Recommender** biblioteku i **Matrix Factorization** trainer (`MatrixFactorizationTrainer`).

**Signali koji se koriste za treniranje:**
- **Kupljene karte** (`Narudzba.Status == "Paid"`) — implicitni feedback, težina `Label = 5f`
- **Recenzije** (`Recenzije` tabela) — eksplicitni feedback, težina `Label = Ocjena` (1–5)

**Matrix Factorization parametri:**
| Parametar | Vrijednost |
|-----------|-----------|
| `NumberOfIterations` | 20 |
| `ApproximationRank` | 64 |
| `MatrixColumnIndexColumnName` | `KorisnikId` |
| `MatrixRowIndexColumnName` | `DogadjajId` |
| `LabelColumnName` | `Label` |

Model se **kešira in-memory** sa TTL od 6 sati (`_cacheTtl = TimeSpan.FromHours(6)`), a retraining se pokreće kad model istekne ili kad se pozove eksplicitno.

Iz treniranog modela, za svakog korisnika sistem računa **predviđeni score** za svaki aktivni događaj koji korisnik već NIJE kupio, i vraća top-N po score-u.

### 1.2. Content-based fallback

Kada korisnik ima manje od 5 interakcija (nedovoljno za smisleno ML treniranje) ili je novi korisnik, sistem koristi content-based mehanizam koji rangira događaje po sličnosti sa profilom korisnika:

**Faktori i težine:**
- Sličnost kategorije sa istorijom kupovina: **težina 1.0** po podudaranju
- Praćeni izvođač u lineup-u događaja: **težina 3.0** po izvođaču
- Praćeni organizator događaja: **težina 2.0**
- Prosječna ocjena događaja: **težina 0.5**

Rezultat je uređen `Score DESC → Datum DESC`.

### 1.3. Sekundarne varijante preporuka

Osim glavne "Za Vas" preporuke, sistem nudi tri dodatna endpoint-a:

- **`GET /api/recommender/trending`** — top događaji po `BrojProdanihKarata` i `BrojPregleda`
- **`GET /api/recommender/slicni/{dogadjajId}`** — sličan događaj po zajedničkim kategorijama (težina 2), zajedničkim izvođačima (težina 3), zajedničkom organizatoru (težina 1), zajedničkom mjestu (težina 1)
- **`GET /api/recommender/nearby`** — geo-proximity filtriranje sa **Haversine formulom** nad `Mjesto.Latitude/Longitude` koordinatama, sortirano po udaljenosti

## 2. Putanja source code-a

### 2.1. Glavna logika servisa
```
GdjeIdes/GdjeIdes.Service/Services/RecommenderService.cs
```

### 2.2. ML.NET data model
```
GdjeIdes/GdjeIdes.Service/Recommender/EventEntry.cs
```

Sadrži klase `EventEntry` (features: `KorisnikId`, `DogadjajId`, `Label`) i `EventPrediction` (output: `Score`).

### 2.3. Interface
```
GdjeIdes/GdjeIdes.Service/Interfaces/IRecommenderService.cs
```

### 2.4. Controller
```
GdjeIdes/GdjeIdes.API/Controllers/RecommenderController.cs
```

Endpointi:
- `GET /api/recommender/trending?count=N`
- `GET /api/recommender/za-vas/{korisnikId}?count=N`
- `GET /api/recommender/slicni/{dogadjajId}?count=N`
- `GET /api/recommender/nearby?latitude=X&longitude=Y&radiusKm=R`

## 3. Putanja u aplikaciji gdje se prikazuju preporuke

### 3.1. Mobile — Početna stranica (trending sekcija)

**Putanja**: Mobile app → Prijava → Bottom nav: **Početna** → sekcija **"U trendu ove sedmice"**

**Fajl**: `GdjeIdes/GdjeIdes-UI/gdjeides_mobile/lib/screens/pocetna_screen.dart`
```dart
final t = await Api.get("recommender/trending", {"count": 10});
```

Prikazuje horizontalni carousel top događaja (`EventTallCard`).

### 3.2. Mobile — Recenzije "Za Vas" tab

**Putanja**: Mobile app → Prijava → Bottom nav: **Recenzije** → tab **"Za Vas"**

**Fajl**: `GdjeIdes/GdjeIdes-UI/gdjeides_mobile/lib/screens/recenzije_screen.dart`
```dart
final path = ["recenzije/praceni", "recenzije/trending", "recenzije/za-vas"][_tab];
```

Prikazuje **personalizirane recenzije** korisnika koji su slični po istoriji interakcija.

### 3.3. Mobile — "Slični događaji" na detalji ekranu

**Putanja**: Mobile app → Otvori bilo koji događaj → skroluj dole → sekcija **"Slični događaji"**

Poziva `GET /api/recommender/slicni/{id}`.

### 3.4. Admin — Komandna tabla (trending analitika)

**Putanja**: Admin desktop → Prijava → **Komandna tabla** → widget **"Top 5 ove sedmice"**

Backend agregira trending podatke koje mobile prikazuje u istoj sekciji.

## 4. Napomena o testnim podacima

Prilikom prvog pokretanja (`docker compose up --build`), `DataSeeder.cs` popuni bazu sa:
- 20 događaja (kroz 18 mjeseci)
- 90 narudžbi (Paid + Pending + Refunded)
- 76 karata (samo Paid)
- 20 recenzija

Ovo je **dovoljno** signala da se ML.NET model uspješno trenira i vraća personalizirane preporuke odmah nakon prvog logina.

Ako je baza svježa i seed nije završen ili korisnik nije ostavio dovoljno signala, aktivira se **content-based fallback** koji koristi kategorije, praćene izvođače i praćene organizatore.
