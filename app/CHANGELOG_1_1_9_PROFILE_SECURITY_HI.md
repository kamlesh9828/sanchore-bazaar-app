# Sanchore Bazaar 1.1.9 — Profile Update Security

- Customer profile updates now go through the authenticated Cloudflare Worker endpoint `/api/updateCustomerProfile`.
- Worker verifies the signed-in Firebase UID and existing profile before changing name, phone, or default address.
- Mobile-number changes validate the 10-digit number, check both `phone_claims` and existing user profiles, and update the old/new phone claim and profile in one Firestore commit.
- Flutter profile editing, address save, and checkout no longer write the protected `users` document directly.
- Firestore Rules remain restrictive; no client permission was widened.

## Validation

- Cloudflare Worker JavaScript syntax checked with `node --check`.
- Flutter build and Firebase Rules emulator compilation require Flutter/Firebase CLI tooling and have not been claimed as passed.
