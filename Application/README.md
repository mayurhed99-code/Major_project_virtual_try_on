# Moda Flutter Commerce App

`Moda` is a fashion-first Flutter commerce app designed to feel premium, fast, and operationally realistic. The codebase now goes beyond a visual MVP and includes simulated backend synchronization, recommendation logic, resilient local caching, structured checkout/payment handling, order management, address CRUD, and a notification center.

## What This Phase Adds

- Real-time style sync flow for cart, wishlist, and profile changes with optimistic updates
- Offline-aware behavior with local cache fallback and reconnect-ready sync status
- Secure token handling via `flutter_secure_storage` with test-safe fallback
- Debounced and fuzzy search with trending/history suggestions and highlighted result matches
- Dynamic multi-select filters with active filter chips and clear-all flow
- Simulated recommendation engine:
  - Because you viewed
  - Similar products
  - Frequently bought together
- Structured order lifecycle:
  - Checkout
  - Payment success/failure
  - Retry failed payments
  - Order history
  - Order detail timeline
- Address management:
  - Add
  - Edit
  - Delete
  - Default address selection
- Notification center for offers, payment alerts, and order updates
- Global sync/network status presentation without adding UI clutter

## Tech Stack

- Flutter
- Riverpod
- GoRouter
- Dio
- SharedPreferences
- Flutter Secure Storage
- Cached Network Image
- Google Fonts
- Intl
- Shimmer

## Architecture

```text
UI -> Controller / ViewModel -> Repository -> Data Source / Backend Simulator
```

### Presentation

- Feature pages, reusable widgets, and shell navigation
- Riverpod controllers coordinate async flows and optimistic updates
- UI contains display logic only, not business rules

### Domain

- Repository contracts
- Product, search, profile, order, notification, and sync models
- Checkout/order/payment abstractions

### Data

- Repository implementations per feature
- `MockApiClient` for asset-backed content
- `BackendSimulatorService` for realistic remote state mutation and order/payment simulation
- Local persistence via `SharedPreferences`
- Secure token persistence via `FlutterSecureStorage`

## State Management Flow

### Cart / Wishlist

1. UI triggers controller action.
2. Controller updates UI state optimistically.
3. Local cache is persisted immediately.
4. Repository attempts backend sync.
5. Sync status is updated to:
   - `synced`
   - `queued`
   - `failed`

### Profile / Addresses

1. Cached snapshot loads first when available.
2. Repository refreshes from backend simulator when online.
3. Address edits update controller state immediately, then sync remotely.

### Orders / Payments

1. Checkout builds a `PlaceOrderInput`.
2. Order repository submits it to the backend simulator.
3. Payment can succeed or fail depending on the simulated method outcome.
4. Payment status screen supports retry.
5. Notifications and profile summaries refresh after order mutations.

## API Handling Strategy

The app uses two data-source layers intentionally:

- `MockApiClient`
  - Asset-backed
  - Good for catalog and seeded profile data
  - Simulates network latency

- `BackendSimulatorService`
  - Mutating backend-like behavior
  - Stores remote-style state locally
  - Handles cart, wishlist, orders, addresses, notifications, query tracking, and interaction logs
  - Simulates offline failures and payment retry behavior

This separation makes it straightforward to replace the simulator with a real REST service later while keeping controllers and most repository contracts stable.

## Folder Structure

```text
lib/
  main.dart
  src/
    app/
      router/
      theme/
    core/
      di/
      errors/
      models/
      services/
      utils/
      widgets/
    features/
      auth/
      cart/
      catalog/
      notifications/
      orders/
      profile/
      shell/
      wishlist/
assets/
  data/
```

## Advanced Features Included

### Discovery and Search

- Personalized feed from recent interaction patterns
- Fuzzy matching for typo-tolerant search
- Trending and history-driven suggestions
- Matched keyword highlighting in product cards and suggestions

### Filters and Listing

- Dynamic filter options from repository data
- Multi-select brand, color, and size filters
- Price and rating filters
- Active filter chips
- Infinite scroll with duplicate-call prevention

### Reliability

- Local cache fallback for important user data
- Graceful offline mode for browsing cached information
- Sync banners and retry-friendly status handling
- Clear empty, loading, and error states

## Running the App

```bash
flutter pub get
flutter run
```

## Verification

```bash
flutter analyze
flutter test
```

## Extending to a Real Backend

To move from simulation to production services:

1. Replace `BackendSimulatorService` methods with real REST calls.
2. Keep repository contracts intact where possible.
3. Move local cache from `SharedPreferences` to a stronger offline store if needed.
4. Replace simulated payment logic with gateway SDK integration.
5. Swap network toggle simulation for real connectivity monitoring.
