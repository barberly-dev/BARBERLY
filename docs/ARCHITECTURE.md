# BARBERLY — Initial Architecture

## System overview

```
Customer Flutter app ─┐
                      ├── Firebase Authentication
Barber Flutter app ───┤
                      ├── Cloud Firestore (tenant-scoped data)
Admin web panel ──────┤
                      ├── Cloud Functions (trusted business logic)
                      └── Firebase Cloud Messaging (push notifications)
                                  |
                           GitHub Actions
                         Android APK builds
```

## Suggested repository layout

- `apps/customer/` — customer Flutter application.
- `apps/barber/` — barber Flutter application.
- `apps/admin/` — platform administration web application.
- `functions/` — trusted server-side functions.
- `firebase/` — Firestore rules, indexes, and Firebase configuration.
- `docs/` — product, architecture, security, and release documentation.
- `.github/workflows/` — CI and APK build workflows.

## Tenant model

Every shop-owned document must carry a shop identifier or live beneath a shop-scoped path. Authorization must derive the caller's shop membership from trusted data, not from a client-supplied shop ID alone.

Suggested conceptual collections:
- `users/{userId}`
- `shops/{shopId}`
- `shops/{shopId}/members/{userId}`
- `shops/{shopId}/staff/{staffId}`
- `shops/{shopId}/invitations/{invitationId}`
- `shops/{shopId}/reservations/{reservationId}`
- `shops/{shopId}/auditLogs/{eventId}`
- `platform/subscriptions/{shopId}`
- `platform/plans/{planId}`

Final schema and indexes must be validated against concrete query patterns before implementation.

## Trusted operations

Cloud Functions should own:
- Invitation creation, validation, expiry, and single-use consumption.
- Reservation creation and active-reservation uniqueness.
- Atomic queue transitions and barber assignment.
- Notification scheduling and delivery.
- Trial activation and subscription state transitions.
- Audit event creation.

Clients must not directly perform privileged state transitions.

## Security baseline

- Default-deny Firestore rules.
- Explicit customer, staff, shop-owner, and platform-admin authorization.
- No cross-tenant reads or writes.
- Validate all input and state transitions on trusted server code.
- Keep secrets out of the repository and mobile binaries.
- Use Firebase App Check where supported.
- Review rules with emulator tests before production.
- Do not store raw OTPs or reusable invitation secrets in client-readable documents.

## Offline and connectivity

The live queue depends on internet connectivity. Clients should show a clear offline state and avoid presenting stale queue data as current. Any queued offline writes that could alter reservation order or state must be rejected or reconciled by trusted server logic.

## Release approach

- Keep development, staging, and production Firebase projects separate.
- Build signed release APKs only through protected CI secrets.
- Never commit keystores, service-account JSON, API secrets, or signing passwords.
