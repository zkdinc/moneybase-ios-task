# MoneyBase iOS

A stock market app built with SwiftUI that displays real-time market summaries and individual stock details, with full offline support.

---

## Features

- Live market summary with auto-refresh every 8 seconds
- Stock detail view with price, change, volume, market cap, and 52-week range
- Search/filter stocks by symbol or name
- Works offline — cached data is shown instantly while a background refresh runs

---

## Architecture

Clean Architecture split across four Swift Package Manager modules. Each layer only depends inward — Presentation never touches Data directly.

```
┌─────────────────────────────────┐
│         Presentation            │  SwiftUI Views, ViewModels, Coordinator
├─────────────────────────────────┤
│            Domain               │  Entities, Use Cases, Repository Protocol
├─────────────────────────────────┤
│             Data                │  API, SwiftData persistence, Mappers
├─────────────────────────────────┤
│             Core                │  Shared: NetworkError, APIConfig, AppLogger
└─────────────────────────────────┘
```

### Modules

| Module | Responsibility |
|---|---|
| **Core** | Shared infrastructure — `NetworkError`, `APIConfig`, `AppLogger`. No business logic. |
| **Domain** | Heart of the app — `Stock` / `StockDetail` entities, use case protocols and implementations. Zero framework dependencies. |
| **Data** | Implements the repository — fetches from Yahoo Finance API, maps DTOs to domain models, persists with SwiftData. |
| **Presentation** | ViewModels (`@Observable`, `@MainActor`), SwiftUI Views, and `AppCoordinator` for navigation. |

---

## Offline-First

The app follows a **cache-first** strategy using SwiftData as the local store:

```
Request comes in
      │
      ▼
Cache has data?
  ├── Yes → Return cached data immediately
  │         + silently refresh from network in background
  └── No  → Fetch from network → cache → return
```

This means the user always sees something instantly. Data is stored in a SwiftData SQLite store on device and persists across launches.

---

## Tech Stack

- **Swift 5.9+**, **SwiftUI**, **Swift Concurrency** (`async/await`)
- **SwiftData** — offline persistence
- **Swift Package Manager** — multi-module architecture
- **`@Observable`** — reactive ViewModels (iOS 17+)
- **Coordinator pattern** — navigation decoupled from Views
- **Yahoo Finance API** via RapidAPI

---

## Project Structure

```
MoneyBaseiOSTask/
├── MoneyBaseiOSTask/          # App target (entry point, DI wiring)
│   └── GeneratedSecrets.swift # API keys — gitignored, never committed
├── Packages/
│   ├── Core/
│   ├── Domain/
│   ├── Data/
│   └── Presentation/
└── scripts/
    ├── coverage.sh            # Per-package code coverage reports
    ├── lint.sh                # SwiftLint
    └── check.sh               # Coverage + lint in one command
```

---

## Setup

1. Clone the repo
2. Create `MoneyBaseiOSTask/GeneratedSecrets.swift` with your RapidAPI credentials:

```swift
enum GeneratedSecrets {
    static let rapidAPIKey  = "YOUR_KEY"
    static let rapidAPIHost = "yh-finance.p.rapidapi.com"
}
```

3. Open `MoneyBaseiOSTask.xcodeproj` and run on simulator or device (iOS 17+)

---

## Tests & Coverage

Unit tests live inside each package. Run all tests:

```bash
swift test --package-path Packages/Domain
swift test --package-path Packages/Data
swift test --package-path Packages/Presentation
```

Generate coverage reports (HTML output in `coverage-reports/`):

```bash
bash scripts/coverage.sh
```

| Package | Line Coverage |
|---|---|
| Domain | ~93% |
| Data | ~98% |
| Presentation | ~98% |
