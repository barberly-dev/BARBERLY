export const ACTIVE_RESERVATION_STATUSES = ['waiting', 'called', 'serving'] as const;
export const TERMINAL_RESERVATION_STATUSES = ['completed', 'cancelled', 'skipped'] as const;

export type ActiveReservationStatus = typeof ACTIVE_RESERVATION_STATUSES[number];
export type TerminalReservationStatus = typeof TERMINAL_RESERVATION_STATUSES[number];

const ALLOWED_TRANSITIONS: Record<string, readonly string[]> = {
  waiting: ['called', 'cancelled', 'skipped'],
  called: ['serving', 'cancelled', 'skipped'],
  serving: ['completed'],
};

export function canTransitionReservation(currentStatus: string, nextStatus: string): boolean {
  return ALLOWED_TRANSITIONS[currentStatus]?.includes(nextStatus) ?? false;
}

export function isActiveReservationStatus(status: string): status is ActiveReservationStatus {
  return (ACTIVE_RESERVATION_STATUSES as readonly string[]).includes(status);
}

export function isTerminalReservationStatus(status: string): status is TerminalReservationStatus {
  return (TERMINAL_RESERVATION_STATUSES as readonly string[]).includes(status);
}

export function isInvitationExpired(expiresAtMillis: number, nowMillis = Date.now()): boolean {
  return !Number.isFinite(expiresAtMillis) || expiresAtMillis <= nowMillis;
}


export function activeReservationMatches(
  active: { shopId?: unknown; reservationId?: unknown; customerId?: unknown } | undefined,
  expected: { shopId: string; reservationId: string; customerId: string },
): boolean {
  return active?.shopId === expected.shopId
    && active.reservationId === expected.reservationId
    && active.customerId === expected.customerId;
}
