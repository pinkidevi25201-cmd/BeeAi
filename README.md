# BEE AI 🐝

A GitHub-ready Android AI assistant starter built with Flutter + a Node.js backend.
The app sends chat messages to your backend; the backend keeps the AI API key private.

## Project structure

- `mobile/` — Flutter Android app
- `server/` — Node.js / Express API proxy

## Requirements

- Flutter SDK (stable)
- Android Studio + Android SDK
- Node.js 20+

## 1. Run the backend

```bash
cd server
cp .env.example .env
```

Edit `.env` and add your API key and model. Never put the key in the Flutter app or commit `.env`.

```bash
npm install
npm run dev
```

The API runs on `http://localhost:3000`.

## 2. Run the Android app

```bash
cd mobile
flutter pub get
flutter run
```

The app defaults to `http://10.0.2.2:3000` for the Android emulator.
For a real Android phone, change the API URL in `mobile/lib/main.dart` to your computer's LAN IP, for example `http://192.168.1.10:3000`, while both devices are on the same Wi-Fi.

For production, deploy the backend with HTTPS and change the URL to your deployed endpoint.

## 3. Create the Android APK

```bash
cd mobile
flutter build apk --release
```

APK output:
`mobile/build/app/outputs/flutter-apk/app-release.apk`

## API configuration

The server uses an OpenAI-compatible Chat Completions endpoint.

Set these in `server/.env`:
- `AI_API_KEY` — provider API key
- `AI_BASE_URL` — provider API base URL (default OpenAI)
- `AI_MODEL` — model name available to your account
- `PORT` — server port (default 3000)

Do not share your API key. API providers may charge for usage; check pricing and set spending limits where available.

## GitHub

Create a repository named `bee-ai`, then from this folder:

```bash
git init
git add .
git commit -m "Initial BEE AI Android app"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/bee-ai.git
git push -u origin main
```

## Current starter features

- Dark purple/blue BEE AI chat UI
- Message bubbles and loading state
- Backend-connected AI replies
- Clear chat
- Backend health endpoint
- API key kept on the server

This is a starter project, not a published APK. You must configure a provider key and run/build it.
