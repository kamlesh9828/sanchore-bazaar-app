# Sanchore Bazaar

Flutter marketplace project for Sanchore Bazaar (source revision 1.3.0+50). Customer, shopkeeper, delivery and admin roles share one Flutter application.

## Latest source revision 1.3.0+50

- Version 1.3.0+50 updates the static website together with the Flutter app: shared Firestore cart/favorites, Hindi categories/statuses, PWA/offline shell, FAQ/contact, SEO metadata, Cloudflare Pages routes and security headers. See `CHANGELOG_1_3_0_HI.md`.
- Previous version 1.2.25+49 aligned supported product units with Hindi labels across Android and website.

## Previous source revision 1.2.25+49

- Website Cart quantity is now capped at 99 across product cards, wishlist actions and Cart controls; the plus button disables at the limit.
- Cart/Wishlist state is normalized again before saving, and wishlist Add to Cart is handled consistently.

- Flutter customer, shopkeeper and delivery registration now use an inline email OTP section with a one-second 60-second resend countdown; the Worker status endpoint restores pending/verified OTP state after the app is reopened.
- Flutter Web Google login uses Firebase Auth popup flow; Android continues to use the native Google Sign-In plugin.
- Firebase Web API key can be supplied through `FIREBASE_WEB_API_KEY`; the static website reads its Browser key from `website/firebase-config.js`. Android configuration remains in `google-services.json` and Cloudflare Worker key remains in its Worker variable.
- Website Google profile completion and checkout now use in-page forms instead of browser prompt/confirm dialogs. Customer order history is available from the footer.
- Added the website privacy, terms, refund and shipping pages, build/check scripts, and a GitHub Actions validation/build workflow.
- Version 1.1.4 fixes OTP state cleanup when ByteLabs rejects an email and prevents Flutter Web from silently falling back to the Android-restricted Firebase API key. Version 1.1.5 removes debug signing from Release builds and skips unusable Flutter Web CI builds when the Browser API key secret is missing.

## Project structure

- `lib/main.dart` – app entry, login, role panels, product listing, cart/checkout and shared visual theme.
- `lib/screens/` – extended customer/admin/shopkeeper screens.
- `lib/services/` – Firebase, Worker API, cart, order, payment, delivery, address and admin services.
- `cloudflare-worker/worker.js` – authenticated backend using Firebase ID token validation and Firestore REST API.
- `firestore.rules` – Firestore access control; user registration profiles and reward ledger writes are Worker-only.

## Firebase and Cloudflare

Keep Firebase API keys separated by client type. The Android configuration in `android/app/google-services.json` must use the Android app key. The static website uses `website/firebase-config.js`; the Flutter Web build reads `FIREBASE_WEB_API_KEY` from `--dart-define` (see `scripts_build_web.sh`). Do not apply Android application restrictions to the Browser key or website referrer restrictions to the Android key. Google Cloud permits only one application-restriction type per key.

The Cloudflare Worker uses its own `FIREBASE_WEB_API_KEY` variable only for Firebase Identity Toolkit account lookups. Keep that Worker variable separate from the browser and Android keys; restrict its API allowlist to Firebase Authentication APIs required by the Worker. Never put service-account or Paytm secrets in client files.

Worker URL used by the app:

`https://sanchore-bazaar-api.kamlesh9828-kp.workers.dev`

Cloudflare Worker production variables/secrets:

| Type | Name | Purpose |
|---|---|---|
| Text | `FIREBASE_PROJECT_ID` | Firebase project ID (`sanchore-bazaar`) |
| Text | `FIREBASE_WEB_API_KEY` | Firebase Web API key |
| Secret | `FIREBASE_SERVICE_ACCOUNT_JSON` | Service account JSON contents |
| Text | `PAYTM_MID` | Paytm Merchant ID |
| Secret | `PAYTM_MERCHANT_KEY` | Paytm Merchant Key (16 characters) |
| Text | `PAYTM_ENV` | `STAGING` or `PRODUCTION` |
| Text | `PAYTM_WEBSITE_NAME` | `WEBSTAGING` or `DEFAULT` |
| Text | `WORKER_PUBLIC_URL` | Public Worker URL used for checkout return |
| Text | `ADMOB_REWARDED_AD_UNIT_ID` | Exact Android Rewarded Ad Unit ID used by SSV verification |

Keep the service account private key and all payment secrets in Cloudflare Secrets only. Never place them in Flutter source, Firestore, or chat.

Deploy the complete `cloudflare-worker/worker.js` file. `GET /health` checks that the Worker and required configuration are present. It does not replace signed-in end-to-end tests.

Publish `firestore.rules` in Firebase Console > Firestore Database > Rules.

## Latest full-order refund / emoji-only catalog correction

See `CHANGELOG_1_2_21_FULL_ORDER_REFUND_EMOJI_CATALOG_HI.md`. Partial/item-wise refunds are disabled. Product catalog photos are disabled across Android, website, and Worker; advertising creative images remain available.

## Chat 42 continuation — source revision 1.2.23+47

- Customers can browse the Android marketplace without logging in; login is required before adding products to the cart/placing an order. The website already supports public catalog browsing and requires login at checkout.
- New shopkeeper products remain hidden until Admin approves them. Price/name/category/unit/expiry/emoji changes are submitted for Admin review; rejection restores the previous approved listing.
- Immutable `product_history` entries record product creation, proposed price/details, stock edits, order stock reservation, purchase restocking, order rejection/cancellation restoration, and failed/expired Paytm stock restoration. Shopkeepers can open each product's price/stock history; Admin has a pending-product approval queue.
- Admin delivery-area controls now collect State, District, City, Town/Village and 6-digit PIN, with a map-drawn polygon and GPS radius. Worker validates PIN + polygon + radius together for mapped areas. Existing PIN-only and radius-only records remain supported; an existing PIN-only area can be upgraded with a map boundary.
- Legal pages now have canonical URLs and descriptions/Open Graph metadata; `sitemap.xml` and `robots.txt` are included, and refund/shipping policy text matches full-order-only and GPS map-boundary behavior.
- Worker API coverage was checked: all 67 statically detected Dart Worker routes have matching dispatch handlers.

## Included marketplace features

- Refunds are full-order only: customers cannot select individual products or quantities. The shopkeeper must confirm receipt and inspect the complete returned order; Admin then reviews one full-order refund. Worker update-time preconditions and a pending-order lock prevent duplicate refund requests/approvals.
- Product expiry dates can be recorded by shopkeepers; expired products are hidden from the website catalog and rejected by the Worker at checkout. Shopkeeper and Admin reports show expiry alerts for expired/next-30-day products.
- Worker duplicate-order protection records rapid repeated order attempts and blocks an identical cart/address/payment request within 90 seconds; repeated cancellation COD restrictions remain active.
- Website My Orders supports full-order refund requests and order-linked support tickets, with the same customer account and Worker authorization as Android.

- Consistent Material 3 green marketplace theme, updated login branding, customer home welcome banner and refreshed product cards.
- Product unit field support (`piece`, `kg`, `gram`, `litre`, `ml`, `pack`) in product creation, Worker storage, product list, cart and order item snapshots. Stock/quantity remain integer values in this revision.
- Cart quantity increment/decrement and remove controls. Cart is cleared only after Worker confirms successful order creation.
- Customer order history no longer requires a composite `customerId + createdAt` index; the screen sorts results locally and displays the actual Firestore error if loading fails.
- Shopkeeper order cards have separate Accept, Reject, App Delivery and External Delivery actions. Worker rejection restores reserved stock atomically.
- Admin can enable/disable COD through a Worker-protected setting (`settings/payment`). Worker rejects new COD orders when disabled.
- Existing fee, settlement, refund, advertisement, product, shop, and order backend flows are retained.
- Customer-facing order, payment, ad and support statuses now use centralized Hindi labels; the order timeline accounts for an accepted delivery-partner assignment without changing the backend READY state.
- Admin has a live read-only revenue overview separating verified advertiser payments, delivered-order commission/platform fees, and amounts still payable to shops/riders.
- Reward-wallet redemption is capped server-side and in checkout preview at 25% of merchandise value per order to comply with Google-served rewarded-ad reward rules.

## Payment status

Checkout supports COD and Paytm Online. Admin can enable/disable COD. Paytm uses server-side Initiate Transaction and checksum generation, then verifies final status with Paytm Transaction Status API before orders become `paid`/`placed`. The client callback alone never marks an order paid. Configure the Paytm variables/secrets above and test with Staging credentials before Production. Unpaid sessions expire after 30 minutes through Cron and reserved stock is restored. The new checkout uses `webview_flutter`; run `flutter pub get`.

## Delivery status

Shopkeeper chooses App Delivery or External Delivery while accepting an order. Delivery staff can GO ONLINE/OFFLINE; GPS presence is refreshed every two minutes. The Worker selects the nearest fresh and available approved delivery person, sends a 60-second offer, and records Accept/Reject. A Cloudflare Cron Trigger runs once per minute to expire offers and search for the next candidate, so actual timeout handling can take 60–120 seconds. Add `* * * * *` under Cloudflare Dashboard > Worker > Settings > Triggers > Cron Triggers. `cloudflare-worker/wrangler.toml` includes the same trigger. External delivery needs no delivery staff account; shopkeeper marks it delivered after the order is READY.

## Location/service-area status

Checkout accepts a readable address and 6-digit PIN. GPS can reverse-geocode and fill the address. Admin can configure State/District/City/Town + PIN with a map polygon and radius; mapped areas require the customer GPS point to satisfy both the polygon and radius checks on the Worker. Legacy PIN-only and radius-only areas remain supported.

## Ads and Reward Wallet

The project includes Android AdMob App/Banner/Rewarded/Interstitial/App Open IDs. Rewarded video is user opt-in. The Worker verifies Google's signed AdMob SSV callback and credits exactly 1 point per verified completed ad; the client callback never writes points. The Customer Wallet shows the balance and ledger. 100 points = ₹1, redeemable at checkout after coupon discount. Configure the callback URL in AdMob and `ADMOB_REWARDED_AD_UNIT_ID` in Cloudflare before testing. Confirm that ad units are approved and have fill; real earnings depend on eligible impressions and AdMob account status.

## Firebase Web App connection (V33)

- Registered web client configuration for the existing Firebase project `sanchore-bazaar` is documented in `FIREBASE_WEB_SETUP_HI.md`.
- `lib/firebase_options.dart` reads the Browser API key from `--dart-define=FIREBASE_WEB_API_KEY=...`; the native Android Firebase configuration remains unchanged.
- Set the Browser key in `website/firebase-config.js` for the static Cloudflare Pages website.
- Run `./scripts_build_web.sh` to build the Flutter web app into `build/web/`.
- Run `./scripts_build_android_debug.sh` to build a test APK. A production Play Store release still requires the owner's release-signing keystore.
- This connects the Flutter web client to the same Firebase project as Android; shared login/data depends on using the same Auth providers, Firestore collections and security rules.
- The archive does not deploy to Cloudflare Pages automatically. For the static storefront, set the Cloudflare Pages project root directory to `website` (not the Flutter `web` folder), with no build command and output directory `.`. The `website/_redirects` and `website/_headers` files provide clean legal/FAQ/contact URLs and response headers. Test a Pages preview URL before changing the current public website. The separate Flutter Web app is built with `scripts_build_web.sh` and is not the same artifact as this static storefront.

## Before Build

See `BEFORE_BUILD_MANUAL_SETUP_HI.md` for required Cloudflare Worker deploy, AdMob SSV callback setup, Firestore Rules publish, Cron and live-test checklist. The app source is intentionally prepared before the APK build.

## Install and test

1. Back up the existing FlutLab project.
2. Import this ZIP as a Flutter project, or replace files while preserving the folder paths.
3. Run `flutter pub get`.
4. Publish `firestore.rules`.
5. Deploy `cloudflare-worker/worker.js` without deleting existing Worker variables/secrets.
6. Test login and customer, shopkeeper, Admin and delivery accounts on a test Firebase project or with test orders before production use.

The Android Release build no longer uses the public debug signing key. For a Play Store build, copy `android/key.properties.example` to `android/key.properties`, create your own upload keystore, and fill in the four private values. `android/key.properties` and keystore files are ignored by Git. Run `./scripts_build_android_release.sh` to build the signed App Bundle. Without the owner keystore, the release remains unsigned; use `./scripts_build_android_debug.sh` only for internal testing.

The GitHub Actions workflow skips the Flutter Web build and artifact upload when the `FIREBASE_WEB_API_KEY` repository secret is absent, instead of producing an unusable empty-key build.

The editing environment used to prepare this archive did not have the Flutter/Dart SDK, so `flutter analyze`, Flutter tests and Android APK build could not be run here. Flutter Web build now requires an explicit Browser-restricted `FIREBASE_WEB_API_KEY`. `scripts_check_project.sh` checks Worker and website JavaScript syntax plus Android JSON/XML configuration. Run Flutter analyzer/build in FlutLab or a Flutter SDK environment before installing the APK.

## 2026-11-19 सुधार स्थिति

वास्तविक संशोधनों, अधूरे बाहरी भुगतान निर्भरता और परीक्षण सीमाओं के लिए `CHANGELOG_SUDHAR_HI.md` तथा `INSTALL_KRAM_HI.md` देखें। Paytm Split Settlement अभी सक्रिय/एकीकृत नहीं है; मौजूदा ledger endpoints वास्तविक बैंक transfer नहीं करते।

## Latest checkout and service-area update (1.0.2+4)
- Admin Dashboard now includes PIN-code delivery-area management (add, activate/deactivate, delete).
- Customer address eligibility checks configured active PIN codes; saved addresses without GPS can be used for PIN-based coverage. GPS radius remains available until PIN configuration is introduced.
- Shopkeeper cannot choose App Delivery when an order has no customer GPS coordinates; External Delivery remains available.
- Paytm initiate failures and terminal gateway failures mark pending orders failed and restore reserved stock atomically. Uncertain/pending transactions remain reserved until verified or the 30-minute expiry cron runs.
- See `FINAL_FEATURES_UPDATE_HI.md` for the remaining Paytm/AdMob account requirements and test limitations.


## AdMob Rewarded Video (Android)
- App ID: `ca-app-pub-6141339446909248~2029595989` (AndroidManifest.xml)
- Banner: `ca-app-pub-6141339446909248/1441458533`
- Rewarded: `ca-app-pub-6141339446909248/2536203308`
- Rewarded ads are loaded after MobileAds initialization. The client callback only displays status; the verified AdMob SSV Worker callback credits the wallet.
- Configure the AdMob SSV callback URL and Worker rewarded ad unit variable before enabling live rewards. See `BEFORE_BUILD_MANUAL_SETUP_HI.md`.


## Revenue and payment routing
- Advertiser Paytm payments are processed using the Cloudflare Worker `PAYTM_MID`; configure the owner's own approved Paytm Merchant account and its bank settlement details.
- AdMob earnings are paid separately to the bank account in the AdMob payments profile and are not automatically imported into the app.
- The Admin revenue screen reports recorded ad payments and delivered-order commission/platform fees separately from shopkeeper and delivery-partner payables. Ledger entries do not themselves transfer money.

## v23 Monetization update
See `CHANGELOG_V23_HI.md` and `MONETIZATION_ROADMAP_HI.md` for sponsored shop/product and local-business ad placement behavior, payment destination separation, and remaining Pro-membership scope.

## v30 Chat 106 update
See `CHANGELOG_CHAT106_V30_HI.md` for the combined Chat 106 feature checklist, shop-addition request workflow, Admin approval/rejection reason, and expanded Admin Pro status/Renew controls.


## Version 1.1.7

Cloudflare Worker DNS email-domain validation now has a bounded timeout and treats temporary resolver failures as retryable service errors instead of invalid-email errors. See `EMAIL_DOMAIN_VALIDATION_UPDATE_1_1_7_HI.md`.


## 1.1.8 Authentication hardening update

- Registration email fields now rebuild the inline OTP component as the email is entered; OTP status restoration is debounced to avoid a Firestore request on every keystroke.
- Pending OTP state is restored from the Worker when the registration screen is reopened, including the server-side expiry and resend countdown.
- Worker CORS now returns an exact allowlisted website origin instead of `*`; native app calls without an Origin header remain supported.
- Registration OTP sending now has an additional limit of 10 requests per 15 minutes per Cloudflare client IP (hashed identifier stored in Firestore), alongside the existing per-email limit.
- Expired OTPs are rejected even if a previous verification flag remains on the record.
- Verified Google accounts remain OTP-free; Apple provider registration stays disabled in line with the current project setup.

The Cloudflare Worker JavaScript syntax check passed. Flutter/Dart SDK was not available in this environment, so an Android/Web build was not run. Live ByteLabs email delivery and deployed Worker behavior still require deployment and runtime verification.


## Version 1.1.9 profile security update

See `CHANGELOG_1_1_9_PROFILE_SECURITY_HI.md`. Customer profile, address-form profile, and checkout profile updates now use the authenticated Cloudflare Worker endpoint. Firestore Rules remain restrictive and are not widened to permit direct client phone-number changes. Deploy the updated `cloudflare-worker/worker.js` before using this endpoint in the updated app.


## Version 1.2.0 website security update

- Escaped Firebase product names, categories, units, product IDs and product images before inserting dynamic product data into website HTML.
- Restricted displayed product images to valid HTTPS URLs and added lazy loading.
- Escaped product names and IDs in cart and wishlist markup.
- Updated the source revision to 1.2.0+24.
- Static project checks pass; Flutter/Dart SDK is unavailable here, so no APK/AAB/Web build is claimed.


## Version 1.2.3+27
- Admin client-side permission check now rejects explicitly deactivated admin accounts, matching the Cloudflare Worker authorization guard.
- See `CHANGELOG_1_2_3_ADMIN_GUARD_HI.md`.

## Version 1.2.4+28 — Shopkeeper / Delivery hardening
- Normalizes Hindi product units (नग/पीस/किलो/ग्राम/लीटर/मिलीलीटर/पैक/पैकेट) to Worker canonical units before validation.
- Prevents delivery GPS heartbeat updates while the delivery account is offline.
- See `CHANGELOG_1_2_4_SHOP_DELIVERY_HI.md` for validation limits.


## अपडेट 1.2.5+29 — Admin कमाई रिपोर्ट
- भुगतान की पुष्टि से पहले वाले ऑर्डर की रकम को वास्तविक कमाई में नहीं गिना जाता। ऐसी रकम अलग लंबित भुगतान के रूप में दिखाई जाती है।


## अपडेट 1.2.6+30 — वेबसाइट सुरक्षा
- प्रोडक्ट emoji टेक्स्ट अब HTML markup की तरह execute/render नहीं होगा; वेबसाइट product list, cart और wishlist सुरक्षित की गई।


## अपडेट 1.2.7+31 — Worker pagination
- Firestore collection reads अब pagination follow करते हैं और safe page limit पार होने पर स्पष्ट error देते हैं।


## Version 1.2.8+32 — Firestore Rules hardening
Complaint, support-ticket and review creation now validates allowed fields and prevents customers from creating pre-resolved tickets/complaints. See `CHANGELOG_1_2_8_FIRESTORE_RULES_HI.md`.


## Version 1.2.9+33
- Full refund approval now reverses the related platform commission and platform-fee income in the Admin revenue view. Refund due/paid status is tracked in the platform ledger.


## Version 1.2.23+47

See `CHANGELOG_1_2_23_REFUND_AUDIT_LOG_HI.md` for the Android refund-button guard, immutable Admin audit trail, Firestore read restrictions, and deployment steps.


## Latest source update

Version **1.4.0+51** adds automated Worker CORS allowlist and registration OTP abuse-limit regression checks. See `CHANGELOG_1_4_0_HI.md` and run `bash scripts_check_project.sh` before building.
