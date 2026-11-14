# BARBERLY

**SMART QUEUE. PERFECT CUT.**

BARBERLY is a queue and appointment management platform for barbershops. It consists of two Android applications and a private web control center.

## Product principles

- Private invitation-based customer access. There is no public shop directory, map, or shop discovery.
- Separate customer and barber Android applications.
- Arabic-first interface with complete right-to-left (RTL) support.
- Secure multi-tenant data isolation: each shop's customers, queue, staff, and reports are scoped to that shop.
- Real-time queue updates and push notifications.
- Subscription-based commercial model with a 14-day trial activated when a shop is first activated.
- No destructive data deletion when a subscription expires.

## Applications

### Customer app
- Register with name and phone number.
- Join a shop only through a valid invitation QR code issued by that shop.
- View the active queue position, number of customers ahead, and estimated waiting time.
- Receive notifications when two customers remain ahead and when their turn is called.
- Cancel an active reservation according to the shop's policy.
- At most one active reservation per customer per shop.

### Barber app
- Create and manage a shop.
- Configure staff members and their availability.
- Issue individual or batch, unique, time-limited, single-use customer invitations.
- Manage remote and walk-in reservations in one queue.
- Call, start, complete, skip, or cancel a turn.
- Configure opening status, breaks, estimated service duration, and queue capacity.
- View customer history, staff statistics, and reports.

### Platform control center
- Manage shops, accounts, subscriptions, plans, and platform statistics.
- Activate, suspend, or extend subscriptions.
- Support a 14-day trial beginning at shop activation.
- Prepare for local payment integration in a later phase.

## Initial technical direction

- Flutter for both Android apps.
- Firebase Authentication, Cloud Firestore, Cloud Functions, Firebase Cloud Messaging, and Firestore Security Rules.
- GitHub Actions for repeatable Android APK builds.
- Server-side validation for invitations, queue transitions, subscription status, and concurrency-sensitive operations.

Firebase billing requirements and service quotas must be reviewed before production deployment. No claim of unlimited free hosting is made.

## Security and queue invariants

1. A customer cannot discover or join a shop without a valid invitation.
2. Invitation tokens are validated on the server, expire, and are single-use.
3. Customers can read only their own profile and reservations; shop staff can access only data for their authorized shop.
4. A customer may have no more than one active reservation per shop.
5. Queue transitions are performed atomically on the server to prevent two staff members from starting the same turn.
6. Push notifications contain only the minimum information needed.
7. Subscription expiry changes access to paid features according to policy; it does not delete shop data.

## Repository status

This repository is the BARBERLY project workspace. Implementation should proceed in small, reviewable steps, beginning with the product specification, architecture, security model, and application scaffolding. Do not modify the separate SchoolPass repository as part of BARBERLY work.

## Project language

The user-facing product is Arabic-first. Technical documentation and source identifiers may use English. All customer-facing screens must support RTL correctly.
