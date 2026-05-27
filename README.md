# WTF Flutter Assessment

This repository contains the complete implementation for the 6-Hour AI-Native Assessment.

## Project Structure
- `shared/` - A common Dart package holding all data models, Riverpod providers, Hive services, and reusable UI components.
- `guru_app/` - The Member-facing Flutter application.
- `trainer_app/` - The Trainer-facing Flutter application.
- `token_server/` - A Node.js Express server that generates 100ms auth tokens.

## How to Run Locally

### 1. Token Server (100ms Auth)
1. Navigate to the `token_server` folder: `cd token_server`
2. Install dependencies: `npm install`
3. Edit the `.env` file and add your `HMS_APP_ACCESS_KEY` and `HMS_APP_SECRET`.
4. Start the server: `npm start` (Runs on port 3000 by default).

### 2. Flutter Apps
Make sure your emulators or devices are running. The apps are configured to hit `http://10.0.2.2:3000` for the token server (the localhost alias for Android emulators). If you run on iOS, change the IP to `localhost` or your local machine IP.

Run the apps:
```bash
# Terminal 1
cd guru_app
flutter run

# Terminal 2
cd trainer_app
flutter run
```

### Manual Testing Script
1. Launch **Trainer App**, login as Aarav.
2. Launch **Guru App**, complete onboarding -> profile "DK".
3. **Chat**: Send messages between the two apps.
4. **Schedule**: From Guru app, request a call. 
5. **Approve**: From Trainer app, go to Requests and hit Approve.
6. **Video Call**: Tap Join on both apps. Test the mic/camera toggles. 
7. **End Call**: Trainer ends the call. Both apps will log the session.
8. Check the **Sessions** tab to see the recorded durations.

## AI Ledger
See `AI_LEDGER.md` for a complete log of AI prompts and implementation details.
