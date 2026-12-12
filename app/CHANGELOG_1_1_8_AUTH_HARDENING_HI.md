# Sanchore Bazaar 1.1.8 — Authentication hardening

## Changes
- Fixed Flutter registration forms so the inline OTP UI reacts when the email field is edited.
- Debounced OTP-status restoration and guarded stale asynchronous responses when the email changes.
- Restricted Worker browser CORS to the production custom domain and this project's Cloudflare Pages domains/previews; removed wildcard origin.
- Added a server-side per-IP OTP-send cap of 10 requests per 15 minutes, in addition to the existing per-email limit. The client IP is SHA-256 hashed before storage.
- Moved OTP expiry validation before the already-verified shortcut, so expired verification records cannot be treated as valid.

## Verification
- ZIP integrity: passed.
- Cloudflare Worker JavaScript syntax (`node --check`): passed.
- CORS allowlist smoke test: passed for production custom domain and Pages preview; rejected an unrelated origin.
- Flutter/Dart build: not run (Flutter/Dart SDK unavailable).
- Live OTP email delivery / deployed Worker: not tested from this environment.
