# Website → Android App Feature Parity

Target repositories:
- Website: `kamlesh9828/sanchore-bazaar` (main)
- Android/Flutter app: `kamlesh9828/sanchore-bazaar-app` (branch: `feature/website-app-feature-parity`)

## Scope

Keep the existing native Flutter app. Bring the website's customer-facing workflows and capabilities into the app while preserving the existing customer, shopkeeper, delivery-partner and admin role flows. Continue using the existing Firebase/Firestore data model and Cloudflare Worker APIs; do not introduce a second order/payment backend.

## Website capabilities identified from the current `index.html`

- Public marketplace browsing, shop directory, product categories, search, filters (express, bestseller, budget, rating) and sorting.
- Location selection, GPS detection, reverse geocoding and service-area validation.
- Hindi/English language switching.
- Customer account: email/password and Google sign-in, registration email OTP, profile view/edit, avatar/cover image, email-change OTP, saved address and logout.
- Cart, quantity controls, wishlist, multi-shop cart replacement confirmation and cart persistence.
- Checkout with address/GPS/PIN, coupon validation, wallet preview/use, bill breakdown, COD and Paytm online payment.
- Order history, live order tracking, rider contact/map route, digital bill/print, full-order refund request and support access.
- VIP/reward wallet entry point.
- Legal/help pages: privacy, terms, refund, shipping, FAQ and contact.

## Initial confirmed gaps from source inspection

- The website exposes a product search field, quick filters (express, bestseller, budget, rating) and a sort control. No matching search/filter UI was found in the current Flutter customer home source.
- The website exposes a Wishlist drawer and favorite actions. The Flutter project has FavoritesService/CustomerService data methods, but no Wishlist/Favorites UI wiring was found in the inspected customer home and extended screen sources.
- Website account editing includes avatar/cover selection and email-change OTP. The Flutter account screen has profile/address editing; full avatar/cover and email-change parity still needs a direct control-by-control check.

These are source-level findings, not device-test results. Other items below remain to be verified before labeling complete.

## Existing Flutter areas to preserve and verify

- Customer browsing, cart/checkout, orders, account, support, wallet and tracking screens.
- Shopkeeper products, inventory, order handling, product approval/history and Pro membership.
- Delivery availability, offer response, order assignment/tracking and earnings.
- Admin products/shops/staff/service areas, COD/payment settings, ads, refunds, settlements, revenue, reports and audit log.
- Existing email OTP, Google sign-in, Paytm, AdMob reward verification and Worker authentication.

## Parity checklist

- [ ] Compare every website customer workflow against the corresponding Flutter screen.
- [ ] Identify UI actions present on the website but missing or incomplete in Flutter.
- [ ] Verify both clients use the same Firestore documents and Worker authorization rules.
- [ ] Verify location, service-area, coupon, cart, wallet and checkout calculations match.
- [ ] Verify COD and Paytm status handling, stock reservation/restoration and duplicate-order protection.
- [ ] Verify order history, live tracking, invoice, refund and customer-support flows.
- [ ] Verify Hindi/English labels and mobile layouts.
- [ ] Run available static checks and Flutter analysis/build; record any environment or external-account blockers.
- [ ] Do not merge to `main` or change live deployment until validation is complete.

## Important validation note

The website is a static HTML/JavaScript client and the app is a native Flutter client. Matching features requires implementing and testing the corresponding Flutter screens and state flows; simply opening the website inside a WebView is not considered feature parity.
