# Sanchore Bazaar 1.2.3+27 — Admin Session Guard

- Admin app-side permission check now rejects accounts explicitly marked `active: false`.
- Cloudflare Worker already enforced the same active-account condition for privileged API endpoints; this aligns the Flutter-side pre-check with the backend.
- This is a UX/consistency guard, not a replacement for Firestore Rules or Worker authorization.
- Static checks: Worker JavaScript syntax, website inline JavaScript syntax, JSON/XML and release-signing safety.
- Flutter analyze/build was not run because Flutter/Dart SDK is unavailable in this environment.
- Firestore Rules syntax was reviewed but not compiled against Firebase Emulator/CLI.
