# Dhofar Services (Flutter + Firebase)

Citizen services app: report municipal issues with photo and location, follow their status
live, receive push notifications when it changes, and view Salalah prayer times from a REST API.
Arabic and English.

**Start here: [GUIDE.md](GUIDE.md)** (setup, how every feature works, security, interview notes).

Quick start:
```bash
flutter pub get
flutterfire configure --project=<your-firebase-project-id>
firebase deploy --only firestore:rules,storage
flutter run
```
