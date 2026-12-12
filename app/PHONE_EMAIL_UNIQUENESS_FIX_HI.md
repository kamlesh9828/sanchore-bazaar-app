SANCHORE BAZAAR – LOGIN / UNIQUE MOBILE + EMAIL FIX

1) Android, Browser, Flutter Web and Cloudflare Worker API keys must be separated by application restriction type. Confirm the exact Firebase Web app Browser key in Firebase Console.
2) Worker endpoint /api/checkRegistrationPhone checks the phone before account creation.
3) Customer, shopkeeper and delivery registration atomically create users/{uid}, phone_claims/{phone}, and email_claims/{emailHash}.
4) Legacy users.phone and users.email records are queried before allowing registration.
5) Firestore Rules prevent direct user edits to phone/email, which would bypass uniqueness.
6) Firebase Authentication still enforces email uniqueness at account creation; disposable email and email OTP checks remain server-side.

CLOUDFLARE ACTION REQUIRED
Set the Browser key in `website/firebase-config.js` and pass it as `FIREBASE_WEB_API_KEY` when building Flutter Web. Set a separate server-side key in the Cloudflare Worker `FIREBASE_WEB_API_KEY` variable; do not use a browser-referrer-restricted key there. Keep the Android key in `google-services.json`. Cloudflare runtime variables do not change automatically from this ZIP. Deploy the Worker and redeploy website folder to Cloudflare Pages.

If API key error remains, verify Identity Toolkit API is enabled for the Google Cloud project and check API-key application/referrer restrictions for the website domain.

Security note: do not share FIREBASE_SERVICE_ACCOUNT_JSON, BYTELABS_MAIL_KEY, or OTP_HASH_SECRET.

Tests: Worker syntax and ZIP integrity can be checked locally. Live Firebase Auth, Firestore Rules, OTP delivery, and Cloudflare deployment need account-side tests.


## Registration error fixes (25-11-2026)
- Website profile creation now refreshes the Firebase ID token and checks the active Firebase user before calling the protected Worker endpoint.
- Missing-token 401 responses show a clear message that Pages/Worker deployment versions and the login session must be checked.
- If customer profile creation fails after Firebase Auth account creation, the website attempts to delete that just-created Auth user before signing out.
- Flutter WorkerApi refreshes the ID token before authenticated requests. Customer/staff registration attempts to delete the just-created Auth user if the Worker profile/application write fails.
- The email OTP is still required for password registration; Google sign-in uses native Google authentication without a separate OTP.
- API-key mismatch cannot be corrected in the Cloudflare account from this source ZIP. Confirm the exact Web app Browser key in Firebase Console for the website and Flutter Web. The Cloudflare Worker must use a separate server-side key restricted to the required Identity Toolkit API.
