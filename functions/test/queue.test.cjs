const test = require('node:test');
const assert = require('node:assert/strict');
const {
  ACTIVE_RESERVATION_STATUSES,
  TERMINAL_RESERVATION_STATUSES,
  canTransitionReservation,
  isActiveReservationStatus,
  isTerminalReservationStatus,
  isInvitationExpired,
  activeReservationMatches,
} = require('../lib/queue.js');

test('only waiting, called and serving reservations remain active', () => {
  assert.deepEqual(ACTIVE_RESERVATION_STATUSES, ['waiting', 'called', 'serving']);
  for (const status of ACTIVE_RESERVATION_STATUSES) assert.equal(isActiveReservationStatus(status), true);
  for (const status of TERMINAL_RESERVATION_STATUSES) assert.equal(isActiveReservationStatus(status), false);
});

test('terminal queue states are explicit and cannot be reopened', () => {
  assert.deepEqual(TERMINAL_RESERVATION_STATUSES, ['completed', 'cancelled', 'skipped']);
  for (const status of TERMINAL_RESERVATION_STATUSES) {
    assert.equal(isTerminalReservationStatus(status), true);
    assert.equal(canTransitionReservation(status, 'waiting'), false);
  }
});

test('queue transitions follow the supported lifecycle', () => {
  assert.equal(canTransitionReservation('waiting', 'called'), true);
  assert.equal(canTransitionReservation('waiting', 'cancelled'), true);
  assert.equal(canTransitionReservation('waiting', 'skipped'), true);
  assert.equal(canTransitionReservation('called', 'serving'), true);
  assert.equal(canTransitionReservation('called', 'cancelled'), true);
  assert.equal(canTransitionReservation('serving', 'completed'), true);
  assert.equal(canTransitionReservation('waiting', 'completed'), false);
  assert.equal(canTransitionReservation('called', 'completed'), false);
  assert.equal(canTransitionReservation('serving', 'cancelled'), false);
  assert.equal(canTransitionReservation('completed', 'serving'), false);
  assert.equal(canTransitionReservation('unknown', 'called'), false);
});

test('invitation expires at its exact expiry boundary', () => {
  const now = 1_800_000_000_000;
  assert.equal(isInvitationExpired(now + 1, now), false);
  assert.equal(isInvitationExpired(now, now), true);
  assert.equal(isInvitationExpired(now - 1, now), true);
  assert.equal(isInvitationExpired(Number.NaN, now), true);
  assert.equal(isInvitationExpired(Number.POSITIVE_INFINITY, now), true);
});


test('terminal transitions require the exact active reservation reference', () => {
  const expected = {
    shopId: 'shop-a',
    reservationId: 'reservation-a',
    customerId: 'customer-a',
  };
  assert.equal(activeReservationMatches({ ...expected }, expected), true);
  assert.equal(activeReservationMatches(undefined, expected), false);
  assert.equal(activeReservationMatches({ ...expected, reservationId: 'other' }, expected), false);
  assert.equal(activeReservationMatches({ ...expected, shopId: 'other' }, expected), false);
  assert.equal(activeReservationMatches({ ...expected, customerId: 'other' }, expected), false);
});
