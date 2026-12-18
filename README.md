# PayFlow — Flutter E-Wallet Showcase (Mock Data)

[![Flutter CI & Pages](https://github.com/xzasakue12/mobile-demo-flow/actions/workflows/ci-and-deploy.yml/badge.svg)](https://github.com/xzasakue12/mobile-demo-flow/actions/workflows/ci-and-deploy.yml)
[![Live Demo](https://img.shields.io/badge/Live_Web_Demo-Try_Now-10B981?style=for-the-badge&logo=flutter&logoColor=white)](https://xzasakue12.github.io/mobile-demo-flow/)
[![Portfolio](https://img.shields.io/badge/Portfolio-xzasakue12.github.io-FFDB70?style=for-the-badge&logo=githubpages&logoColor=121212)](https://xzasakue12.github.io/)

Interactive, 100% mock-data **Flutter E-Wallet** showcase built by **Natthasit Chaisaeng** to demonstrate clean fintech architecture, persistent state management (`HydratedBloc`), declarative navigation (`GoRouter`), dependency injection (`GetIt`), QR code flows (`qr_flutter`), digital payment slips, and automated Unit/Bloc/Widget tests (`bloc_test` + `mocktail`).

- 🚀 **Interactive Web Demo:** https://xzasakue12.github.io/mobile-demo-flow/
- 🌐 **Developer Portfolio:** https://xzasakue12.github.io/

![PayFlow desktop showcase: framed phone, project intro and Live Bloc Inspector](docs/screenshots/desktop-home.jpg)

| Success moment | Phone layout |
| --- | --- |
| ![Digital slip with self-drawing check and confetti](docs/screenshots/desktop-slip.jpg) | ![Full-screen mobile layout](docs/screenshots/mobile-home.jpg) |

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

## Design & Motion

- **Instant splash:** an HTML/CSS splash paints in the first few milliseconds and fades out on Flutter's `flutter-first-frame` event, so there is no blank screen while the engine loads.
- **WebAssembly build:** deployed with `flutter build web --wasm` (JS fallback included). In a local throttled benchmark the first frame arrived about 2x sooner than the JS build.
- **Bundled typography:** Manrope for UI text, Noto Sans Thai as fallback (also supplies the `฿` sign), tabular figures so amounts never jitter. Both fonts are SIL OFL 1.1, subset to the glyphs the app uses.
- **Motion system (`lib/core/motion`):** fade + slide page transitions, staggered entrance on Home, balance count-up, and a Hero flight from a transaction icon into its Digital Slip.
- **Interactive wallet card:** 3D tilt and a light sheen that follow the mouse (desktop only).
- **Success moment:** self-drawing check badge and a one-shot confetti burst only right after a payment; old slips open calmly.
- **QR viewfinder:** corner brackets with a sweeping scan line in the mock camera mode.
- **Desktop showcase shell:** realistic device frame (status bar, camera pill, side buttons), a backdrop tinted per route, and a **Live Bloc Inspector** that streams every `WalletBloc` event and the state it produced through `UI → WalletBloc → Repository → HydratedStorage`.
- **Accessibility:** every animation turns off when the OS asks for reduced motion (`prefers-reduced-motion` on the web).

---

## Architecture

```mermaid
flowchart TD
    UI["Presentation Layer (7 Pages + Responsive Mobile Showcase Shell)"] --> BLOC["WalletBloc (HydratedBloc — Local Persistence)"]
    BLOC -. "BlocObserver" .-> INSPECTOR["Live Bloc Inspector (desktop panel)"]
    BLOC --> REPO["WalletRepository Interface (GetIt DI)"]
    REPO --> MOCK["MockWalletRepository (Validation & Latency Simulation)"]
    ROUTER["GoRouter (Declarative Routes & /slip/:id)"] --> UI
```

```text
lib/
├── core/
│   ├── di/injection.dart                 # GetIt service locator with test overrides
│   ├── motion/motion.dart                # Page transitions, stagger, reduced-motion switch
│   ├── router/app_router.dart            # GoRouter routes + desktop phone showcase shell
│   ├── theme/app_theme.dart              # Dark fintech design system
│   └── utils/currency_formatter.dart     # THB formatting & reference IDs
├── data/
│   ├── models/                           # Equatable + JSON-serializable immutable models
│   └── repositories/                     # Abstract contract + MockWalletRepository
└── features/wallet/
    ├── bloc/                             # HydratedBloc, sealed events, Equatable state
    └── presentation/
        ├── inspector/                    # BlocObserver feeding the Live Bloc Inspector
        ├── pages/                        # Home, Top-Up, Transfer, QR Pay, Bills, History, Slip
        └── widgets/                      # Balance card, tiles, showcase shell, success effects, QR viewfinder
assets/fonts/                             # Manrope + Noto Sans Thai subsets with OFL licences
web/index.html                            # Splash screen and link-preview meta
```

---

## Automated Testing (16 Passing Tests)

| Suite | Coverage |
| --- | --- |
| `test/core/currency_formatter_test.dart` | THB formatting, signed credit/debit display, reference ID generation |
| `test/data/mock_wallet_repository_test.dart` | Initial seed snapshot, top-up limits, insufficient balance validation, duplicate bill guard |
| `test/features/wallet/wallet_bloc_test.dart` | `blocTest` + `mocktail` flows for start, top-up, transfer failure, bill payment & points, visibility toggle, and `HydratedBloc` JSON round-trip |
| `test/features/wallet/bloc_inspector_test.dart` | Readable event names in release builds, newest-first history with resulting state, size cap |
| `test/widget_test.dart` | Full `PayFlowApp` widget render, quick actions, and balance visibility toggle |

