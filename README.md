# PayFlow — Flutter E-Wallet Showcase (Mock Demo)

Interactive, 100% mock-data **Flutter E-Wallet** showcase built by **Natthasit Chaisaeng** to demonstrate clean fintech architecture, persistent state management (`HydratedBloc`), declarative navigation (`GoRouter`), dependency injection (`GetIt`), QR code flows (`qr_flutter`), digital payment slips, and automated Unit/Bloc/Widget tests (`bloc_test` + `mocktail`).

> **Live Web Demo (after enabling GitHub Pages):** `https://xzasakue12.github.io/mobile-demo-flow/`
> **Portfolio:** `https://xzasakue12.github.io`

---

## Features You Can Test Immediately (No Login / API Keys Required)

- **Wallet Dashboard:** Hide/show balance toggle, reward points accrual on spending, Money In / Money Out summary, and one-tap **Reset Demo Data**.
- **Instant Top-Up:** Quick preset chips (`฿100`–`฿5,000`), channel selector, amount validation, and instant Digital Slip generation.
- **Peer Transfers:** Quick mock contacts, recipient validation, real-time insufficient-balance guard, and custom transfer notes.
- **QR Pay & Receive:**
  - *Scan & Pay (Mock):* Tap realistic demo merchant QR cards to test the full QR checkout & receipt flow on any browser/device.
  - *My QR (Receive):* Renders a real scannable QR code via `qr_flutter` with optional requested amount & copyable payload.
- **Merchant Bill Payments:** Pay unpaid bills with a pre-payment confirmation bottom sheet (showing balance after payment) and revisit settled bills' slips.
- **Searchable Transaction History:** Filter by `Top-Up`, `Transfer`, `QR Payment`, or `Bill Payment` plus keyword/reference search.
- **Persistent State (`HydratedBloc`):** Perform transactions and reload the browser — your balance, bills, and slips persist automatically.

---

## Architecture

```mermaid
flowchart TD
    UI["Presentation Layer (7 Pages + Responsive Mobile Shell)"] --> BLOC["WalletBloc (HydratedBloc — Local Persistence)"]
    BLOC --> REPO["WalletRepository Interface (GetIt DI)"]
    REPO --> MOCK["MockWalletRepository (Validation & Latency Simulation)"]
    ROUTER["GoRouter (Declarative Routes & /slip/:id)"] --> UI
```

```text
lib/
├── core/
│   ├── di/injection.dart                 # GetIt service locator with test overrides
│   ├── router/app_router.dart            # GoRouter routes + desktop phone showcase shell
│   ├── theme/app_theme.dart              # Dark fintech design system
│   └── utils/currency_formatter.dart     # THB formatting & reference IDs
├── data/
│   ├── models/                           # Equatable + JSON-serializable immutable models
│   └── repositories/                     # Abstract contract + MockWalletRepository
└── features/wallet/
    ├── bloc/                             # HydratedBloc, sealed events, Equatable state
    └── presentation/
        ├── pages/                        # Home, Top-Up, Transfer, QR Pay, Bills, History, Slip
        └── widgets/                      # WalletBalanceCard, TransactionTile, MobileShowcaseShell
```

---

## Run Locally & Run Tests

```bash
# Install packages
flutter pub get

# Static analysis
flutter analyze

# Run all Unit, Bloc (bloc_test + mocktail), and Widget tests
flutter test

# Run locally on Chrome / Android / iOS
flutter run -d chrome
```

---

## Deploy to GitHub Pages

1. Push this project to `main` on `https://github.com/xzasakue12/mobile-demo-flow`.
2. In GitHub repo **Settings → Pages → Build and deployment → Source**, choose **GitHub Actions**.
3. GitHub Actions automatically runs `flutter analyze`, `flutter test`, builds Flutter Web, and publishes the live interactive demo to `https://xzasakue12.github.io/mobile-demo-flow/`.
