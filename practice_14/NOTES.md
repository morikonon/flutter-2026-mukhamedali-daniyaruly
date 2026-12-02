# Practice 14 — Ship It

## Level 1 — Identity and version
- `version: 1.0.1+2` → **1.0.1** is `versionName` (`CFBundleShortVersionString`): for **people** — shown in the store and in About, semver: major.minor.patch.
- **+2** is `versionCode` (`CFBundleVersion`): for **the store** — an integer that must go **up on every upload**, otherwise the upload is rejected. Users never see it.
- Gradle reads both from pubspec through `flutter.versionCode` / `flutter.versionName`, so the version lives in one file. Hard-coding `versionCode = 1` makes About keep saying `(1)` whatever pubspec says — the third upload gets refused.

## Level 2 — The key
- Keystore: `~/upload-keystore.jks` (outside the repo). Backup: **[where — e.g. a private cloud folder / USB drive]** (no password here).
- `keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk`:
```
[paste output here: Owner: CN=..., alias upload — not "Android Debug"]
```
- If I had committed the key **and** `key.properties`: anyone could sign an APK with my `applicationId` and my signature — Android would install it as an **update** of my app over the real one (with access to its data), and could upload it to my store listing if they had the account.
- **Play App Signing**: Google keeps the real *app signing* key; mine is only the *upload* key. A leaked or lost upload key can be reset through Play support — the app's identity is not lost.
- Scrubbing a file from history (then rotate the key anyway — it is already public):
```
git filter-repo --invert-paths --path android/key.properties --path-glob '*.jks'
git push --force --all
```

## Level 3 — Environments
- The dev host switch cannot be a `fromEnvironment`: those are **compile-time constants**, baked into the binary at build. A tester changes the host **at runtime** without rebuilding, so it lives in `shared_preferences` and is read in `main()`.
- It must never be visible in release: anyone could point the production app at their own server (phishing, captured tokens). `kDebugMode` is a const, so in release the branch and the tile are removed by the compiler (tree shaking).
- Built without the env file with a laptop-only host (`10.0.2.2:8080`): on a phone that address is the phone itself → no connection → the Offline view; About shows `local · 10.0.2.2:8080`, which says why in one line.

## Level 5 — Release
- Sizes: `app-arm64-v8a-release.apk` **[__ MB]** vs `app-debug.apk` **[__ MB]**.
- Crash log without symbols: only addresses and obfuscated names — `#00 abs 0000007a3c1e4f2c virt ... _kDartIsolateSnapshotInstructions+0x1b2f2c` — no file, no line.
- Turn it back into file names:
```
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```
- `.aab` cannot be installed directly: it is a bundle for the store, which builds per-device APKs from it.
