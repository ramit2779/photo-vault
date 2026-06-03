# photo_vault

Private encrypted photo vault with decoy vault support.

## Architecture

```
lib/
  app/          # router + MaterialApp wrapper
  core/         # constants, encryption stub, secure storage
  data/         # Isar models + repository impl
  domain/       # entities, repository interfaces, use cases
  presentation/ # Riverpod providers + screens
```

## Setup

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Security

- Screen capture blocked via `FLAG_SECURE` (Android) — platform default (iOS)
- PINs stored in `flutter_secure_storage` (EncryptedSharedPreferences / Keychain)
- Decoy vault: wrong PIN opens a separate empty gallery
- Phase 2: libsodium XSalsa20-Poly1305 file encryption via `sodium_plus`

## Screens

| Route | Screen |
|-------|--------|
| `/splash` | Boot → `/lock` after 800 ms |
| `/lock` | Biometric + 6-digit PIN pad |
| `/gallery` | Photo grid (placeholder) |
| `/settings` | Settings list (placeholder) |
