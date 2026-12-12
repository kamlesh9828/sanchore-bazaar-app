# Firebase Rules — Profile Security (1.1.9)

## Project source review

The bundled `firestore.rules` keeps customer profile self-updates restricted to approved low-risk fields (`name`, `photoUrl`, `updatedAt`, `defaultAddress`, `profileUpdatedAt`). It explicitly requires the user's `phone`, `email`, `role`, and `approved` values to remain unchanged for client self-updates. The catch-all rule denies unmatched access.

## What changed

The app's profile edit, address-save profile sync, and checkout profile sync now call the authenticated Cloudflare Worker route `/api/updateCustomerProfile`. The Worker checks the authenticated UID, validates the 10-digit phone number, checks the phone claim and existing profiles, and atomically updates phone claims and profile. This avoids weakening Firestore Rules to permit arbitrary client phone changes.

## Important deployment note

This audit checks the rules file bundled in this source ZIP. It does **not** prove that the same rules are currently published in the Firebase Console. Compare/publish the bundled `firestore.rules` only after confirming it is the intended current ruleset. Do not add a client rule that permits changing `phone`.
