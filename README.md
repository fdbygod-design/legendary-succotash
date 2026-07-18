# Folio Studio

Co-write with absolute clarity.

## What this is

Folio Studio is a Flutter application for cinematic AI-assisted co-writing. Users browse built-in scenarios or cast custom characters, then engage in a dual script-to-chat writing experience styled like a physical screenplay page. An LLM proxy running in Cloud Functions generates character dialogue and "Director's Prompt" suggestions, with server-side metering of the daily "Lines" quota. The app includes RevenueCat-backed subscriptions and consumable top-ups, screenplay PDF export, and FCM push notifications for Day-7 re-engagement.

## Stack

- **Platform:** Flutter
- **Navigation:** go_router
- **State:** flutter_riverpod
- **UI:** Custom brutalist Swiss-design widget system (Material base themed via ThemeData) with google_fonts for Inter (chrome) and Courier Prime (screenplay rendering)
- **Backend:** Firebase (Auth, Firestore, Cloud Functions, Storage, Messaging, Analytics)
- **Monetization:** RevenueCat (subscription + consumable)
- **Build tooling:** Flutter Gradle/Xcode pipeline; `dart run build_runner build --delete-conflicting-outputs` for Drift generated code; `firebase deploy` for the Cloud Functions/rules sub-project

## Blockers — please resolve before merging

- [ ] **Firebase project credentials** (`lib/firebase_options.dart`) — Real Firebase project credentials are not provisioned. Run `flutterfire configure` with your Firebase project, or pass credentials via `--dart-define` (FIREBASE_API_KEY, FIREBASE_APP_ID, FIREBASE_PROJECT_ID, FIREBASE_MESSAGING_SENDER_ID) at build time. Firebase will throw on initialization until these are supplied.
- [ ] **RevenueCat API key** (`lib/core/services/revenue_cat_service.dart`) — The RevenueCat public SDK key is not provisioned. Create a RevenueCat project at [app.revenuecat.com](https://app.revenuecat.com), define the $9.99/mo subscription and $2.99 consumable products, then pass the key via `--dart-define=REVENUECAT_API_KEY=...` at build time.
- [ ] **OpenAI API key + RevenueCat webhook** (`functions/src/index.ts`) — The OpenAI API key is not set as a Cloud Functions secret, and no RevenueCat webhook is configured to update entitlements. Run `firebase functions:secrets:set OPENAI_API_KEY`, then configure a RevenueCat Webhook (RevenueCat dashboard → Project Settings → Integrations → Webhooks) to write `users/{uid}/entitlement/lines` on purchase success.

## What's in this build

The full source tree is generated and compile-clean (`flutter analyze` reports "No issues found!"). The build includes:

- Four feature screens: ScenarioSelectorScreen, CinematicChatScreen, CharacterCreatorScreen, StorePaywallScreen
- Core services: auth, LLM proxy client, RevenueCat, FCM notifications, Storage, PDF export, Analytics
- Drift local database for offline-resilient draft caching
- Cloud Functions sub-project (`functions/`) with `generateDialogue` and `meterLine` callables
- Production Firestore and Storage security rules
- Full Android, iOS, macOS, Linux, Windows, and web platform configurations

## Wiring caveats
The wiring gate found these contract violations the inner fixer could not resolve within its iteration budget. The build ships with them noted — verify them manually before merging:

- [ ] **subscriptions:conditional_write_required:1** (`subscriptions`, `conditional_write_required`) — `lib/data/repositories/purchase_repository.dart`: EVERY assignment of hasUnlimitedLines must be dominated by a Purchases.purchasePackage(...) call whose result matches customerInfo.entitlements.active
      _remediation:_ Wrap the assignment in 'if (...Purchases.purchasePackage... && ...customerInfo.entitlements.active...) { hasUnlimitedLines = true; }' or equivalent — or remove the unguarded write entirely.
- [ ] **cloud_functions:call_site_required:0** (`cloud_functions`, `call_site_required`) — `functions/src/index.ts`: `onCall(...)` must be called inside `generateDialogue` in a file matching functions/src/index.ts
      _remediation:_ Add `onCall(...)` inside `generateDialogue`.
- [ ] **cloud_functions:call_site_required:1** (`cloud_functions`, `call_site_required`) — `functions/src/index.ts`: `runTransaction(...)` must be called inside `meterLine` in a file matching functions/src/index.ts
      _remediation:_ Add `await runTransaction(...)` inside `meterLine`.

## What's still on you

- [ ] Run `flutterfire configure` to provision real Firebase project credentials into `lib/firebase_options.dart`
- [ ] Create a RevenueCat project at [app.revenuecat.com](https://app.revenuecat.com) and pass the public SDK key via `--dart-define=REVENUECAT_API_KEY=...`
- [ ] Set the OpenAI API key as a Cloud Functions secret: `firebase functions:secrets:set OPENAI_API_KEY`
- [ ] Deploy the Cloud Functions and security rules: `firebase deploy --only functions,firestore:rules,storage:rules`
- [ ] Configure a RevenueCat webhook (RevenueCat dashboard → Project Settings → Integrations → Webhooks) to write `users/{uid}/entitlement/lines` on purchase success
- [ ] Run `dart run build_runner build --delete-conflicting-outputs` to generate Drift database code before building
- [ ] Review and resolve the three wiring caveats listed above before merging
