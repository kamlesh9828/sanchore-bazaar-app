# Sanchore Bazaar Cloudflare Worker

Deploy `worker.js` as the existing Sanchore Bazaar Worker.

## Required existing Firebase bindings
- `FIREBASE_PROJECT_ID` (Variable)
- `FIREBASE_WEB_API_KEY` (Variable)
- `FIREBASE_SERVICE_ACCOUNT_JSON` (Secret)

## Paytm settings
- `PAYTM_MID` (Variable)
- `PAYTM_MERCHANT_KEY` (Secret; never expose to the Flutter app)
- `PAYTM_ENV=STAGING` for tests or `PRODUCTION` after Paytm activation
- `PAYTM_WEBSITE_NAME=WEBSTAGING` for staging or `DEFAULT` for production
- `WORKER_PUBLIC_URL=https://sanchore-bazaar-api.kamlesh9828-kp.workers.dev`

Paytm uses server-side Initiate Transaction and server-side Transaction Status verification. The app never marks a payment paid based only on a client callback.

## Cron Trigger
Add `* * * * *` under Cloudflare Dashboard > Worker > Settings > Triggers > Cron Triggers. This runs nearest-delivery offer assignment and expires unpaid Paytm sessions. `wrangler.toml` contains the same trigger for Wrangler deployments.

## Registration OTP enforcement
- Customer profile creation and staff applications are accepted by the Worker only after the same Firebase account email has a verified OTP from the previous 5 minutes (OTP validity).
- Client-side direct creation of `/users/{uid}` is disabled in `firestore.rules`; publish the updated rules.

## Reward Wallet / AdMob SSV
- Set `ADMOB_REWARDED_AD_UNIT_ID` to the exact rewarded ad unit ID configured in AdMob (Android default in this app: `ca-app-pub-6141339446909248/2536203308`).
- In AdMob → Apps → Sanchore Bazaar → Rewarded ad unit → Advanced settings → Server-side verification, set callback URL to `https://sanchore-bazaar-api.kamlesh9828-kp.workers.dev/api/admob/ssv` and verify/save it.
- The app creates a one-use reward session and passes its ID as SSV custom data. The Worker verifies Google's ECDSA signature, checks the one-use session and credits exactly 1 point once per transaction. Client callbacks never write wallet points.
- Publish the updated `firestore.rules` so users can read only their own reward transaction history; all wallet writes remain Worker-only.
- Conversion: 100 points = ₹1. Checkout applies available points after coupon discount and deducts them atomically with order creation.

## ByteLabs Email OTP
- OTP is valid for 5 minutes; resend is limited to once per 60 seconds and at most 5 sends per 15-minute window per email. Verification allows at most 5 wrong attempts.
- A second server-side limit allows at most 10 OTP-send requests per 15 minutes per Cloudflare client IP. The IP is SHA-256 hashed before it is stored in Firestore; the raw IP is not stored.
- Browser CORS is restricted to `https://sanchorebazaar.bg5.net`, the alternate Cloudflare domain `https://sanchorebazaar.eu.org`, `https://sanchore-bazaar.pages.dev`, and this project's single-label Pages preview hosts (`https://<preview>.sanchore-bazaar.pages.dev`). Native app requests without an Origin header continue to work. Add any future production website origin to `isAllowedBrowserOrigin()` before switching domains.
- `BYTELABS_MAIL_KEY` (Secret)
- `BYTELABS_FROM_EMAIL` (Variable; set exactly to `noreply@sanchorebazaar.bg5.net` after verifying this sender in ByteLabs)
- `OTP_HASH_SECRET` (Secret; existing OTP hashing secret)

The worker sends registration OTP messages through ByteLabs Email API. Keep the API key out of Flutter/mobile code. See `BYTELABS_EMAIL_OTP_SETUP_HI.md`.


## Customer profile updates (1.1.9)

`POST /api/updateCustomerProfile` is an authenticated endpoint. It updates the caller's own `users/{uid}` profile and optional `defaultAddress`. A phone change is accepted only after a 10-digit validation and a uniqueness check against both `phone_claims` and existing user documents. The old claim, new claim, and profile update are committed together. Keep the Firestore self-update rule restrictive; do not allow clients to write `phone` directly.

## Admin-only demo shops (v1.5)
The Admin panel can seed ten clearly labeled demo shops and 30 sample products using `POST /api/admin/seedDemoShops`. Every document is tagged `isDemoShop: true`; the endpoint requires an approved Admin role and is wrapped by the Admin audit logger. Before production release, use `POST /api/admin/deleteDemoShops` from the Admin panel to remove only records with that exact flag. Deploy this Worker before using the buttons. Demo shops use the Admin UID as their owner because no fake Firebase Auth shopkeeper accounts are created; test shopkeeper-specific workflows with a separately approved test staff account.
