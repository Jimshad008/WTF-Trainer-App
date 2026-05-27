# AI Ledger

| Prompt # | Tool | Intent | Output / Impact | Commit / Location |
|---|---|---|---|---|
| 1 | AI Agent | Generate token server setup using express and jsonwebtoken. | Created `token_server/server.js` | Initial Scaffolding |
| 2 | AI Agent | Create shared domain models for Member and Trainer. | Created `user.dart`, `message.dart`, etc. | Models Setup |
| 3 | AI Agent | Set up local storage via Hive and state management via Riverpod. | Created `auth_service.dart`, `chat_service.dart`. | Services Setup |
| 4 | AI Agent | Scaffold Guru App with GoRouter navigation. | Created `main.dart` with routing logic. | Guru App Init |
| 5 | AI Agent | Generate UI for Chat List and Conversation with typing simulation. | Implemented `chat_list_screen.dart`, `conversation_screen.dart`. | Chat UI |
| 6 | AI Agent | Create Schedule Screen with date/time parsing. | Implemented `schedule_screen.dart` | Scheduling feature |
| 7 | AI Agent | Integrate HMSSDK flutter for video calling. | Created `in_call_screen.dart` with HMSUpdateListener. | Video Call Setup |
| 8 | AI Agent | Scaffold Trainer App with basic UI. | Built Trainer app layout. | Trainer App Init |
| 9 | AI Agent | Add DevPanel for observability. | Implemented `dev_panel.dart` | Observability |
| 10 | AI Agent | Fix HMS UpdateListener missing overrides. | Added empty implementations for all required HMSSDK listener methods. | Debugging HMSSDK |

## Debugging Log
- **Error:** `HMSSDK listener abstract methods not implemented`
- **Fix:** AI identified the missing overrides in `InCallScreen` and generated dummy handlers for `onRoleChangeRequest`, `onSessionStoreAvailable` etc.
