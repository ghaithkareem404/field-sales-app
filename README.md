# Field Sales (Cash Van + Pre-Sales) — demo build

Flutter app for field sales reps. This build runs entirely on the phone with sample data; sync is simulated.

- Login PIN: `1234`
- Every push to `main` builds a release APK (GitHub Actions) and publishes it under **Releases**.
- The `android/` folder is generated in CI by `flutter create`, so it is not committed.

Run locally: `flutter create --platforms=android .` then `flutter run`.
