# BARBERLY — Spark-first Architecture

## Production system

```
Customer Android app ─┐
                      ├── Firebase Authentication (Email/Password + verified email)
Barber Android app ───┤
                      ├── Cloud Firestore (atomic transactions + strict Security Rules)
                      └── Firebase Cloud Messaging (optional future notifications)
```

The production apps are designed to run on Firebase Spark without Cloud Functions or a linked billing account. Client operations use Firestore transactions, and every privileged state change is constrained by Firestore Security Rules and emulator tests.

## Tenant model

- `profiles/{uid}` stores the user's private profile and single active shop link.
- `shops/{shopId}` stores the shop profile.
- `shops/{shopId}/members/{uid}` stores owner/customer membership.
- `shops/{shopId}/invitations/{token}` stores short-lived, single-use invitation tokens.
- `shops/{shopId}/reservations/{reservationId}` stores the shop queue.
- `shops/{shopId}/meta/queue` serializes queue numbers and active counts.
- `activeReservations/{uid}` enforces one active reservation per customer.

There is no public shop directory, map, or city search. A customer joins only through a private, expiring QR invitation issued by a shop member.

## Atomic operations

The Android clients use Firestore transactions for:
- Shop creation with owner membership and queue metadata.
- Invitation creation and one-time redemption.
- Remote reservations and walk-in queue entries.
- Queue transitions and active-reservation cleanup.
- Shop open/closed status.

Security Rules validate caller identity, verified email, shop membership, allowed state transitions, and matching atomic writes using `getAfter()`. Queue metadata cannot be changed independently of the reservation that justifies the change.

## Security baseline

- Default-deny Firestore rules.
- Email verification required for all app data.
- Customer profile reads are owner-only.
- Shop data is readable only by members.
- Customers can read only their own reservations; shop staff can list the shop queue.
- Invitation tokens are random, time-limited, and single-use.
- Client writes to membership, reservations, active-reservation pointers, and queue metadata are accepted only as validated atomic transactions.
- No service-account JSON, private keys, or signing credentials in source control.

## Spark and Cloud Functions

Firebase Cloud Functions deployment requires Blaze and a linked Cloud Billing account. BARBERLY production does not deploy or call Cloud Functions while Spark-only operation is required. The `functions/` directory is retained for emulator-side backend tests and future optional migration; it is not part of the current production request path.

## Offline and connectivity

The live queue requires internet access. The app must show connectivity/errors clearly and must not present cached queue data as current. Queue writes are transactional and should be retried only after refreshing current server state.

## Release approach

- Keep Firebase Spark selected; do not link a billing account.
- CI validates Firestore rules with emulators only; it never deploys Firebase resources.
- Any future rules deployment requires explicit owner approval. Cloud Functions deployment also requires a separately approved Blaze billing change.
- Build one universal Release APK per application through GitHub Actions.
- Production signing requires the owner's stable keystore; test-signed artifacts are not production-update compatible.
