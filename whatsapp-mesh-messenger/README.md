# WhatsApp-Style Mesh Messenger

A production-ready, WhatsApp-inspired messaging application for Android and iOS with offline mesh networking via Bluetooth Low Energy, Bluetooth Classic, Wi-Fi Direct, and Wi-Fi Aware.

## Features

- **WhatsApp-style UI**: Chats, Updates (Status), Communities, and Calls tabs
- **Mesh messaging**: Multi-hop offline communication without internet
- **End-to-end encryption**: Signal Protocol-style, intermediate nodes cannot read messages
- **Username-based messaging**: No phone number required
- **Local file transfer**: Photos, videos, documents, voice messages
- **Background operation**: Foreground services (Android) / background modes (iOS)
- **Admin dashboard**: User and network monitoring

## Tech Stack

| Layer | Technology |
|-------|------------|
| Mobile frontend | Flutter (Dart) — single codebase for Android & iOS |
| Backend | Node.js + Express + Socket.io |
| Database | PostgreSQL + Redis |
| Encryption | libsodium / Signal Protocol equivalent |
| Mesh | BLE, Bluetooth Classic, Wi-Fi Direct, Wi-Fi Aware |

## Project Structure

```
whatsapp-mesh-messenger/
├── mobile/                 # Flutter application
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart
│   │   ├── core/             # theme, di, network, storage, crypto
│   │   ├── features/
│   │   │   ├── auth/
│   │   │   ├── chat/
│   │   │   ├── contacts/
│   │   │   ├── status/
│   │   │   ├── calls/
│   │   │   ├── mesh/
│   │   │   └── settings/
│   │   └── shared/           # widgets, constants, utils
│   ├── android/              # Android native code
│   ├── ios/                  # iOS native code
│   ├── pubspec.yaml
│   └── test/
├── backend/                  # Node.js API & relay
│   ├── src/
│   │   ├── config/
│   │   ├── controllers/
│   │   │   ├── auth.controller.js
│   │   │   ├── chat.controller.js
│   │   │   ├── user.controller.js
│   │   │   └── mesh.controller.js
│   │   ├── models/
│   │   ├── routes/
│   │   ├── services/
│   │   │   ├── auth.service.js
│   │   │   ├── chat.service.js
│   │   │   ├── encryption.service.js
│   │   │   ├── mesh.service.js
│   │   │   └── notification.service.js
│   │   ├── socket/
│   │   │   └── chat.socket.js
│   │   ├── middleware/
│   │   │   └── auth.middleware.js
│   │   └── utils/
│   ├── tests/
│   ├── package.json
│   └── .env.example
├── database/
│   └── schema.sql
├── docs/
│   ├── API.md
│   ├── DEPLOYMENT.md
│   └── ARCHITECTURE.md
└── .gitignore
```

## Getting Started

### Prerequisites
- Flutter SDK (3.0+)
- Node.js (18+) and npm
- PostgreSQL + Redis
- Android Studio / Xcode for mobile builds

### Backend Setup

```bash
cd backend
cp .env.example .env
npm install
# Edit .env with your database credentials
npm run migrate      # or run database/schema.sql manually
npm run dev
```

### Mobile Setup

```bash
cd mobile
flutter pub get
flutter run
```

### Android Build

```bash
cd mobile/android
./gradlew assembleRelease   # produces app-release.apk / app-release.aab
```

## Mesh Networking

The mesh engine discovers nearby devices over BLE/Wi-Fi Direct, routes encrypted multi-hop packets, and provides store-and-forward delivery. Intermediate nodes never see plaintext.

## Security

- End-to-end encryption (Signal Protocol style)
- Forward secrecy, replay attack prevention, rate limiting
- Intermediate nodes only handle encrypted packets

## License

MIT — original brand identity, no WhatsApp proprietary assets used.
