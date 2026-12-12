# Sanchore Bazaar v1.6.3+56 — Auth & Session Fix

## इस रिलीज़ में source-level सुधार
- ग्राहक Registration के बाद Firebase Auth session को तुरंत sign-out नहीं किया जाता।
- OTP सत्यापन और profile creation के बाद बने हुए Firebase user तथा Firestore customer profile को दोबारा जाँचा जाता है।
- सफल Registration के बाद Login screen पर वापस भेजने के बजाय सीधे Customer Home खोला जाता है।
- Email/Password Login, Google Login और Password Reset में email को trim करके lowercase किया जाता है।
- Email और Google Login दोनों में `active == false` खाते को रोका जाता है।
- Admin Direct Login नहीं जोड़ा गया; Admin access Firebase authentication + Firestore role/approval checks से ही रहता है।
- Project validation में Flutter auth-flow के source contract checks जोड़े गए और release version assertion को 1.6.3+56 किया गया।

## Validation
- `bash scripts_check_project.sh` सफल: Worker tests, security checks, website syntax/SEO checks, Android config JSON/XML और नए auth contract checks पास।
- Flutter/Dart SDK इस build environment में उपलब्ध नहीं था; इसलिए `flutter analyze`, Android APK/AAB build, Flutter Web build और वास्तविक device/browser authentication tests नहीं चलाए जा सके।

## Firebase Console में अभी भी live जाँच आवश्यक
- `sanchore-bazaar` project की Firebase Web API key, Android API key restrictions और Cloudflare Worker की अलग server-side key की पुष्टि।
- Authentication में Email/Password और Google providers enabled हों।
- Authorized domains में वास्तविक website domains शामिल हों।
- Password reset email template, sender/domain configuration और reset-link delivery की जाँच।
- Cloudflare Worker secrets/variables और Firestore Rules को सही project में deploy/publish करना।

यह source-level सुधार है; बाहरी Firebase/Cloudflare account पर deploy या live delivery का दावा नहीं है।
