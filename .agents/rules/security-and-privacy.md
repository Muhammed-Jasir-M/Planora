# Security and Privacy Rules — Planora

Planora is an offline-first app that keeps data on the device. These rules cover app lock, secrets, backups, permissions, and data handling. Facts about the current implementation are summarized here only where needed; details are in `.agents/references/project-structure.md`, `.agents/references/db-schema.md`, and `.agents/references/known-issues.md`.

## 1. App lock (VERIFIED)

- `LockService` (`lib/core/services/lock_service.dart`) stores a PIN **hash** in `flutter_secure_storage`; biometrics use `local_auth`.
- The hash is unsalted SHA-256 (KI-25). The PIN is protected by secure storage, not by a strong key-derivation function.
- `LockGate` re-locks when the app resumes after pause and allows a 2-second grace window plus an optional user-configured auto-lock delay (Immediately / 1 minute / 5 minutes). It wraps `MainPage` only; onboarding and username screens sit outside it (KI-14).
- PIN creation asks for the PIN twice (create + confirm); changing or disabling the lock verifies the current PIN first.

Rules:
- Never describe the PIN as "encrypted" in code, UI text, or docs. Say "stored as a hash in secure storage".
- Do not change hashing, storage keys, the grace window, or lock flow without an approved plan that includes migration of existing PINs and a rollback path.
- Never log, print, or include the PIN, its hash, or biometric results in errors, SnackBars, backups, or analytics.
- Do not store the PIN or any secret in `get_storage`, plain files, or backups.
- Any change that touches lock state must keep `LockGate` behavior: lock on background, unlock required before showing task data.

## 2. Backups and exports

- Exports are **plain, unencrypted** JSON or CSV in the temp directory, shared with `share_plus` (KI-26). They contain all task and category data.
- Backups do not include preferences, lock flags, or the PIN (KI-08).
- Do not add encryption, cloud upload, or a new sharing target without approval. Do not use words such as "encrypted", "secure backup", or "complete backup" in UI text.
- Restore replaces local data. Any restore work must validate input first and confirm destructively with `DConfirmDialog` (KI-02).
- Do not write exports anywhere other than the temp directory used today, and do not leave extra copies of user data on disk.

## 3. Privacy and data handling

- All user data stays on the device. No analytics, crash reporting, or custom network calls were found at audit time, and none may be added without approval.
- `google_fonts` can fetch fonts at runtime (UNKNOWN whether it does in practice; KI-34). Do not add other network behavior, and do not add new `GoogleFonts.*` usage.
- Task titles and notes are personal data. Keep them out of logs, notification channel names, and error messages shown outside the app UI.
- Notification text is visible on lock screens. Do not put more task detail in a notification than the existing helper already does without asking.

## 4. Permissions and platform

- Requested permissions today: notifications, exact alarms, boot completion, vibration, biometrics (Android manifest) and background modes (iOS). Do not add a permission or entitlement without approval.
- iOS lacks `NSFaceIDUsageDescription` (KI-27). Platform files are out of scope in ordinary tasks.
- `AppPermissions.openAppSettings()` recurses into itself (KI-24); do not call it.
- Exact-alarm scheduling falls back to inexact on error; do not assume reminders fire at exact times.
- Release signing and `applicationId` mismatches (KI-28, KI-29) are never changed by agents in ordinary work.

## 5. Handling secrets in the repo

Never commit keystores, signing passwords, tokens, or `.env`-style files, and never paste them into instruction files or plans. If you find one, report it; do not copy it.

## 6. Reporting

If a task exposes a security or privacy risk that is not in `known-issues.md`, describe it to the user and ask whether to register it. Do not silently fix it.
