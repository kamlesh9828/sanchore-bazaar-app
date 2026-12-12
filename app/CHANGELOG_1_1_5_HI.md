# Sanchore Bazaar 1.1.5+19 — Build Safety Update

- Android Release build अब debug keystore से sign नहीं होगा।
- Owner-only `android/key.properties` और private keystore के लिए sample template जोड़ा।
- Release App Bundle के लिए `scripts_build_android_release.sh` जोड़ा।
- GitHub Actions में Firebase Browser API key secret absent होने पर Flutter Web build और upload skip होता है।
- Flutter SDK इस environment में उपलब्ध नहीं था, इसलिए Gradle/Flutter build run नहीं हुआ।
