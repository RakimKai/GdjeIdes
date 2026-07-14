# **Gdje Ideš?**
Seminarski rad za predmet Razvoj Softvera II

Platforma za pronalaženje i kupovinu karata za događaje u BiH — koncerti, sportski događaji, pozorište, festivali, konferencije. Aplikacija se sastoji od **backend API-ja** (ASP.NET Core + SQL + RabbitMQ), **desktop admin app-a** (Flutter Windows) i **mobilne app-a** (Flutter Android).

---

# Upute za pokretanje:

## 1. Backend (Docker)
```bash
cd GdjeIdes
docker compose up -d --build
```

Docker compose automatski:
- Podigne **SQL Server** (port 1402) i **RabbitMQ** (5672/15672)
- Buildaše i pokreće **API** na `http://localhost:5285`
- Primjenjuje **EF Core migracije** i **DataSeeder** (kroz čist C#) puni bazu demo podacima: 6 mjesta, 5 organizatora, 10 izvođača, 20 događaja, 90 narudžbi, 76 karata, 20 recenzija.

Swagger UI: `http://localhost:5285/swagger`
RabbitMQ UI: `http://localhost:15672` (guest/guest)

## 2. Mobile aplikacija (Flutter Android)
1. Pokrenuti Android emulator (Android Studio → Device Manager).
2. U terminalu:
```bash
cd GdjeIdes/GdjeIdes-UI/gdjeides_mobile
flutter pub get
flutter run --dart-define=baseUrl=http://10.0.2.2:5285/api/
```

**Napomena o portu**: `10.0.2.2` je alias za host machine kad se koristi standardni Android emulator. Za druge:
- Genymotion: `10.0.3.2`
- Fizički Android uređaj: IP adresa računara na LAN mreži
- iOS simulator (macOS): `localhost`

**Prvi build APK-a traje ~4–8 minuta** (Gradle preuzima zavisnosti i kompajlira Kotlin/Dart). Naredni buildovi su sekunde.

## 3. Admin aplikacija (Flutter Windows)
```bash
cd GdjeIdes/GdjeIdes-UI/gdjeides_admin
flutter pub get
flutter run -d windows --dart-define=baseUrl=http://localhost:5285/api/
```

## Kredencijali
| Uloga | Korisničko ime | Lozinka |
|-------|----------------|---------|
| Administrator (desktop) | `desktop` | `test` |
| Organizator (desktop) | `organizator` | `test` |
| Korisnik (mobile) | `mobile` | `test` |

---

## Stripe (test)
| Polje | Vrijednost |
|-------|-----------|
| Broj kartice | `4242 4242 4242 4242` |
| CVC | bilo koje 3 cifre |
| Datum isteka | bilo koji u budućnosti |

Ako `Stripe:SecretKey` nije postavljen u `.env`, checkout automatski koristi **demo fallback** (`/api/narudzbe/{id}/simuliraj-placanje`) — plaćanje se markira uspješnim bez stvarnog Stripe poziva.

## Promo kodovi
| Kod | Popust |
|-----|--------|
| `WELCOME10` | 10% |
| `STUDENT15` | 15% |
| `RS220` | 20% |

---

## Sistem preporuke (RECOMMENDER)
1. Prijava na mobilnu aplikaciju: `mobile / test`
2. Otvoriti tab **Recenzije** → tab **"Za Vas"** — prikazuje personalizirane preporuke recenzija.
3. Alternativno na **Početnoj** stranici sekcija **"U trendu ove sedmice"** koristi trending endpoint istog `RecommenderService`-a.

### Kako funkcioniše
Backend `GdjeIdes.Service/Recommender/` koristi **Microsoft.ML Matrix Factorization** (collaborative filtering) sa content-based fallback-om:
- **Collaborative** — uči iz interakcija (Paid narudžbe, praćeni izvođači/organizatori, kategorije događaja koje je korisnik posjetio).
- **Content-based** — kad korisnik nema dovoljno signala (< 5), sistem koristi sličnost po kategoriji + žanru + organizatoru za trenutno aktivne događaje.
- **Nearby** — geo-proximity filter (haversine distance na `Mjesto.Latitude/Longitude`).

Endpointi:
```
GET /api/recommender/trending?count=N
GET /api/recommender/za-vas/{korisnikId}?count=N
GET /api/recommender/nearby?latitude=X&longitude=Y
GET /api/recommender/slicni/{dogadjajId}
```

---

## RabbitMQ (email publisher)
`GdjeIdes.RabbitMQ/` je mailer worker projekat koji se pokreće kao servis `gdjeides-mailer` unutar `docker-compose.yml` (build kroz `Dockerfile.mailer`). Publisher u API-ju objavljuje event pri prelasku narudžbe iz `Pending → Paid` (state machine `PendingState.cs`), a mailer worker konzumira taj event i šalje email.

---

## Ostale bitne funkcionalnosti

- **QR kod** — svaka karta ima QR kod (QRCoder na backendu, prikaz `qr_flutter` na mobile).
- **PDF/CSV izvještaji** — `ReportsController` sa QuestPDF (`/reports/export/pdf/dashboard`) + CSV (`/reports/export/csv/prodaja`, `csv/korisnici`).
- **State machine** narudžbi — `PendingState → PaidState → RefundedState/CancelledState`.
- **JWT auth** — bearer token u `Authorization` headeru.
- **Favoriti** — mobile srce ikona toggle-uje `/api/favoriti/toggle/{dogadjajId}`.
- **Recenzije lajkovi + komentari** — full CRUD (`/recenzije/{id}/lajkaj`, `/recenzije/{id}/komentari`).

---

## Struktura projekta

```
GdjeIdes/
├── GdjeIdes.API/              # REST API + JWT + Program.cs (Migrate + DataSeeder)
├── GdjeIdes.Service/          # Business logika, State Machine, ML Recommender
├── GdjeIdes.Model/            # Entiteti, DTO, Requests, SearchObjects
├── GdjeIdes.RabbitMQ/         # Mailer worker (EasyNetQ + MailKit)
├── GdjeIdes.Tests/            # xUnit integration testovi
├── GdjeIdes-UI/
│   ├── gdjeides_admin/        # Flutter Windows admin
│   └── gdjeides_mobile/       # Flutter Android mobile
├── docker-compose.yml         # SQL + RabbitMQ + API + Mailer
├── Dockerfile                 # API image
└── Dockerfile.mailer          # Mailer worker image
```

## Testovi
```bash
dotnet test GdjeIdes.Tests/GdjeIdes.Tests.csproj
```
xUnit + `WebApplicationFactory<Program>` sa in-memory EF bazom — nije potreban SQL Server.
