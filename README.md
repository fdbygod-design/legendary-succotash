# CloakScan

Local-first scanning. Zero cloud leaks.

## What this is

CloakScan is a 100% offline-first document scanner built in Flutter. It captures documents via native edge-detection scanning, extracts text on-device with Google ML Kit OCR, stores everything in a local SQLite database with instant search, and exports watermark-free PDFs — all with zero cloud dependency. A RevenueCat-backed $9.99/year premium subscription with a 3-day trial gates unlimited scans and exports.

## Stack

- **Platform:** Flutter
- **Navigation:** go_router
- **State:** flutter_riverpod — providers hold scan-session state, live OCR-search results over the local DB, and RevenueCat entitlement state
- **UI:** Material app themed to the CloakScan brand (neon #00FF66 on #0E0E10, JetBrains Mono / Inter, 4px-corner neo-brutalist search bar)
- **Monetization:** RevenueCat subscription ($9.99/year, 3-day trial)
- **Build tooling:** `flutter pub get` + drift codegen via `dart run build_runner build --delete-conflicting-outputs`

## Blockers — please resolve before merging

- [ ] **RevenueCat API keys** (`lib/core/config/revenuecat_config.dart`) — Real RevenueCat public SDK keys (iOS `appl_...` / Android `goog_...`) are not provisioned; only placeholder values are present. Without these, `Purchases.configure` is skipped at runtime and subscriptions won't function.
  - Create a CloakScan project at [app.revenuecat.com](https://app.revenuecat.com)
  - Copy the iOS and Android public SDK keys from the project settings
  - Replace `_iosKey` and `_androidKey` in `lib/core/config/revenuecat_config.dart`
  - Configure the `cloakscan_premium` entitlement and an annual package ($9.99) with a 3-day introductory trial

## What's in this build

A complete Flutter project with 120+ generated files across 5 architecture layers:

- **Foundation:** Brand theme, RevenueCat config, Drift database schema (with generated code), data models for documents and pages
- **Services:** Document DAO with LIKE-based OCR-text search and reactive watch streams, ML Kit OCR service, Cunning Document Scanner integration with camera permission handling, image filtering/rotation (B&W / Grayscale / Original), PDF generation + native share sheet, RevenueCat purchase service with entitlement gating
- **State & widgets:** Riverpod providers for documents, scanning sessions, and purchases; document grid tile with search-match highlighting; custom edge-detection overlay painter
- **Screens:** DocumentDashboardScreen (browse + OCR search), CameraScanScreen (live edge detection + auto-capture), DocumentReviewScreen (crop/filter/rotate + OCR text drawer + PDF export), PaywallScreen ($9.99/year + 3-day trial)
- **App root:** GoRouter route table, main entry point with database initialization + RevenueCat configuration

Full platform scaffolding for Android, iOS, macOS, Linux, Web, and Windows. The project compiles cleanly with 0 errors and drift codegen is complete.

## Wiring caveats

The wiring gate found these contract violations the inner fixer could not resolve within its iteration budget. The build ships with them noted — verify them manually before merging:

- [ ] **subscriptions:conditional_write_required:1** (`subscriptions`, `conditional_write_required`) — `lib/services/purchase_service.dart`: EVERY assignment of isPremium must be dominated by a Purchases.purchasePackage(...) call whose result matches customerInfo.entitlements.active.containsKey
      _remediation:_ Wrap the assignment in 'if (...Purchases.purchasePackage... && ...customerInfo.entitlements.active.containsKey...) { isPremium = true; }' or equivalent — or remove the unguarded write entirely.

## What's still on you

- [ ] Provision RevenueCat keys and configure the premium entitlement (see Blockers above)
- [ ] Review and fix the `isPremium` assignment in `lib/services/purchase_service.dart` (see Wiring caveats above)
- [ ] Run locally: `flutter pub get && dart run build_runner build --delete-conflicting-outputs && flutter run`
- [ ] Verify iOS deployment target is set to 15.5+ in `ios/Podfile` (required by google_mlkit_text_recognition)
- [ ] Test document scanning and OCR on a real device — `cunning_document_scanner` wraps community native UIs that need on-device validation
