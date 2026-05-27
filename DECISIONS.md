# Decisions & ADRs

## ADR 1: State Management (Riverpod)
**Context:** We need a reactive, robust state management solution to handle multiple services (Auth, Chat, RTC).
**Decision:** Selected `flutter_riverpod`. It provides safe dependency injection and works flawlessly with our stream-based Hive storage services.
**Consequences:** Easier testability and strictly typed providers. We use `ConsumerWidget` and `ConsumerStatefulWidget` globally.

## ADR 2: Storage (Hive + Streams)
**Context:** The app needs local-first storage with a "live" feel across chat and call requests.
**Decision:** Used `hive_flutter` for fast local NoSQL storage. Wrapped the Hive reads/writes inside singleton Service classes (`ChatService`, `CallService`) that expose `StreamController<T>.broadcast()`.
**Consequences:** UI listens to `StreamBuilder` and automatically rebuilds when data changes, giving a real-time feel without a cloud backend like Firebase.

## ADR 3: RTC Strategy (100ms)
**Context:** We need to implement 100ms SDK for video calls, requiring roles (trainer, member) and secure token generation.
**Decision:** Built a standalone Node.js Express server (`token_server`) to handle JWT signing safely. The Flutter apps fetch this token during the `PreJoinScreen` phase before passing it to the `InCallScreen` where `HMSSDK` is initialized.
**Consequences:** Security keys aren't hardcoded in the frontend. Role permissions are explicitly mapped and handled securely by the 100ms backend.
