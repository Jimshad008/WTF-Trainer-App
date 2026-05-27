# System Architecture

## Overview
The solution uses a monorepo approach with a standalone Node.js backend for token generation and a local `shared` Dart package to enforce DRY (Don't Repeat Yourself) principles across the two Flutter apps.

## Components

### 1. Shared Package (`shared/`)
Acts as the core business logic layer.
- **Models:** Strictly typed classes (`User`, `Message`, `SessionLog`) with `toJson`/`fromJson` serialization.
- **Services:** Riverpod providers injecting singletons. They handle Hive database I/O and emit state through Dart `Streams`.
- **UI Toolkit:** Common widgets like `RoleAppBar` and the debug `DevPanel` to ensure a consistent design language.

### 2. Guru App (Member)
- Consumes the `shared` package.
- Uses `go_router` for clean declarative navigation.
- Main flows: Onboarding -> Dashboard -> Chat / Schedule / Sessions.

### 3. Trainer App
- Also consumes the `shared` package.
- Specialized workflows for approving pending call requests and ending active WebRTC sessions for all users.

### 4. Token Server
- A lightweight `express` server.
- Takes `userId`, `role`, and `roomId`.
- Returns an HMAC-SHA256 signed JWT valid for 100ms room access.

## Data Flow (Example: Requesting a Call)
1. **Guru App** creates a `CallRequest` model and passes it to `CallService.createRequest()`.
2. `CallService` saves it to local Hive storage and adds it to the `callRequestsStream`.
3. **Trainer App** (listening to the same Hive box via its own instance in dev) sees the updated stream and renders the request in the pending list.
4. Trainer approves -> `CallService` updates the status and generates a `RoomMeta` linked to a 100ms Room ID.
