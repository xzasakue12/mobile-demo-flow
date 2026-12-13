# PayFlow — Flutter E-Wallet Showcase (Mock Data)

[![Flutter CI & Pages](https://github.com/xzasakue12/mobile-demo-flow/actions/workflows/ci-and-deploy.yml/badge.svg)](https://github.com/xzasakue12/mobile-demo-flow/actions/workflows/ci-and-deploy.yml)
[![Live Demo](https://img.shields.io/badge/Live_Web_Demo-Try_Now-10B981?style=for-the-badge&logo=flutter&logoColor=white)](https://xzasakue12.github.io/mobile-demo-flow/)
[![Portfolio](https://img.shields.io/badge/Portfolio-xzasakue12.github.io-FFDB70?style=for-the-badge&logo=githubpages&logoColor=121212)](https://xzasakue12.github.io/)

Interactive, 100% mock-data **Flutter E-Wallet** showcase built by **Natthasit Chaisaeng** to demonstrate clean fintech architecture, persistent state management (`HydratedBloc`), declarative navigation (`GoRouter`), dependency injection (`GetIt`), QR code flows (`qr_flutter`), digital payment slips, and automated Unit/Bloc/Widget tests (`bloc_test` + `mocktail`).

- 🚀 **Interactive Web Demo:** https://xzasakue12.github.io/mobile-demo-flow/
- 🌐 **Developer Portfolio:** https://xzasakue12.github.io/

---

## Features You Can Test Immediately (No Login / API Keys Required)

- **Wallet Dashboard:** Hide/show balance toggle, automatic reward points accrual on spending, Money In / Money Out summary, and one-tap **Reset Demo Data**.
- **Instant Top-Up:** Quick preset chips (`฿100`–`฿5,000`), channel selector, amount validation, and instant Digital Slip generation.
- **Peer Transfers:** Quick mock contacts, recipient validation, real-time insufficient-balance guard, and custom transfer notes.
- **QR Pay & Receive:**
  - *Scan & Pay (Mock):* Tap demo merchant QR cards to test the full QR checkout & receipt flow on any browser/device.
  - *My QR (Receive):* Renders a real scannable QR code via `qr_flutter` with optional requested amount & copyable payload.
- **Merchant Bill Payments:** Pay unpaid bills with a confirmation bottom sheet showing balance after payment, and revisit settled bills' digital slips.
- **Searchable Transaction History:** Filter by `Top-Up`, `Transfer`, `QR Payment`, or `Bill Payment` plus keyword/reference search.
- **Persistent State (`HydratedBloc`):** Perform transactions and reload the browser — your balance, bills, and slips persist automatically.

---

## Architecture

```mermaid
flowchart TD
    UI["Presentation Layer (7 Pages + Responsive Mobile Showcase Shell)"] --> BLOC["WalletBloc (HydratedBloc — Local Persistence)"]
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

## Automated Testing (14 Passing Tests)

| Suite | Coverage |
| --- | --- |
| `test/core/currency_formatter_test.dart` | THB formatting, signed credit/debit display, reference ID generation |
| `test/data/mock_wallet_repository_test.dart` | Initial seed snapshot, top-up limits, insufficient balance validation, duplicate bill guard |
| `test/features/wallet/wallet_bloc_test.dart` | `blocTest` + `mocktail` flows for start, top-up, transfer failure, bill payment & points, visibility toggle, and `HydratedBloc` JSON round-trip |
| `test/widget_test.dart` | Full `PayFlowApp` widget render, quick actions, and balance visibility toggle |

---

## Run Locally

```bash
# Install dependencies
flutter pub get

# Static analysis
flutter analyze

# Run all Unit, Bloc, and Widget tests
flutter test

# Launch in Chrome / Android / iOS
flutter run -d chrome
```
