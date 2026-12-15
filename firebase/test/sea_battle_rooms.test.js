// The Realtime Database rules for online Sea Battle rooms, against the
// emulator: who may create, join, play in and leave a room.
//
// Run with `npm test` in this folder (needs the Firebase CLI and Java).

import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';

const CODE = 'ABC234';
const ROOM = `sea_battle_rooms/${CODE}`;
const HOST = 'host';
const GUEST = 'guest';
const STRANGER = 'stranger';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-bardak',
    database: {
      rules: readFileSync(new URL('../database.rules.json', import.meta.url), 'utf8'),
      host: '127.0.0.1',
      port: 9000,
    },
  });
});

after(() => env.cleanup());

beforeEach(() => env.clearDatabase());

/** The database as [uid] sees it; signed out without one. */
const as = (uid) =>
  (uid ? env.authenticatedContext(uid) : env.unauthenticatedContext()).database();

const ref = (uid, path = '') => as(uid).ref(`${ROOM}${path ? `/${path}` : ''}`);

/** Sets the room up as it stands, past the rules. */
const given = (room) =>
  env.withSecurityRulesDisabled((context) =>
    context.database().ref(ROOM).set(room),
  );

const waitingRoom = () => ({
  host: HOST,
  status: 'waiting',
  createdAt: Date.now() - 1000,
});

const placingRoom = (extra = {}) => ({
  ...waitingRoom(),
  guest: GUEST,
  status: 'placing',
  ...extra,
});

/** A battle with the turn at [turn], and the given [shots]. */
const battleRoom = (turn = HOST, shots = undefined) =>
  placingRoom({ status: 'battle', turn, ...(shots && { shots }) });

const shot = (by, extra = {}) => ({ by, row: 3, column: 4, ...extra });

describe('creating a room', () => {
  test('a player may open a waiting room as its host', async () => {
    await assertSucceeds(ref(HOST).set(waitingRoom()));
  });

  test('no one may open a room for someone else', async () => {
    await assertFails(ref(STRANGER).set(waitingRoom()));
  });

  test('a signed-out player may not open a room', async () => {
    await assertFails(ref(null).set(waitingRoom()));
  });

  test('a room opens only as waiting', async () => {
    await assertFails(ref(HOST).set({ ...waitingRoom(), status: 'battle' }));
  });

  test('a room needs its creation time, and not a future one', async () => {
    const { createdAt, ...noTime } = waitingRoom();
    await assertFails(ref(HOST).set(noTime));
    await assertFails(
      ref(HOST).set({ ...waitingRoom(), createdAt: Date.now() + 60_000 }),
    );
  });

  test('a taken code may not be opened again', async () => {
    await given(waitingRoom());
    await assertFails(ref(HOST).set(waitingRoom()));
  });

  test('only codes the app makes may be used', async () => {
    for (const code of ['ABC23O', 'abc234', 'ABC2345', 'ABC23']) {
      await assertFails(
        as(HOST).ref(`sea_battle_rooms/${code}`).set(waitingRoom()),
      );
    }
  });

  test('a room keeps to its own fields', async () => {
    await assertFails(ref(HOST).set({ ...waitingRoom(), score: 3 }));
  });
});

describe('reading a room', () => {
  test('its players may read it all', async () => {
    await given(placingRoom());
    await assertSucceeds(ref(HOST).get());
    await assertSucceeds(ref(GUEST).get());
  });

  test('anyone else may read only what joining needs', async () => {
    await given(placingRoom());
    await assertFails(ref(STRANGER).get());
    await assertSucceeds(ref(STRANGER, 'status').get());
    await assertSucceeds(ref(STRANGER, 'createdAt').get());
    await assertSucceeds(ref(STRANGER, 'guest').get());
    await assertFails(ref(STRANGER, 'host').get());
  });

  test('a signed-out player may read nothing', async () => {
    await given(waitingRoom());
    await assertFails(ref(null, 'status').get());
  });
});

describe('joining a room', () => {
  const join = (uid) => ref(uid).update({ guest: uid, status: 'placing' });

  test('a player may take the free seat of a waiting room', async () => {
    await given(waitingRoom());
    await assertSucceeds(join(GUEST));
  });

  test('the host may not take the seat too', async () => {
    await given(waitingRoom());
    await assertFails(join(HOST));
  });

  test('a taken seat may not be taken again', async () => {
    await given(placingRoom());
    await assertFails(join(STRANGER));
  });

  test('a seat is taken only by the one sitting in it', async () => {
    await given(waitingRoom());
    await assertFails(ref(STRANGER).update({ guest: GUEST, status: 'placing' }));
  });
});

describe('the room status', () => {
  const setStatus = (uid, status, extra = {}) =>
    ref(uid).update({ status, ...extra });

  test('the host starts the battle with a first turn', async () => {
    await given(placingRoom());
    await assertSucceeds(setStatus(HOST, 'battle', { turn: GUEST }));
  });

  test('a battle never starts without a first turn', async () => {
    await given(placingRoom());
    await assertFails(setStatus(HOST, 'battle'));
  });

  test('the guest may not start the battle', async () => {
    await given(placingRoom());
    await assertFails(setStatus(GUEST, 'battle', { turn: GUEST }));
  });

  test('the first turn goes to one of the players', async () => {
    await given(placingRoom());
    await assertFails(setStatus(HOST, 'battle', { turn: STRANGER }));
  });

  test('a battle may finish', async () => {
    await given(battleRoom());
    await assertSucceeds(setStatus(GUEST, 'finished'));
  });

  test('a room never goes back', async () => {
    await given(battleRoom());
    await assertFails(setStatus(HOST, 'placing'));
    await assertFails(setStatus(HOST, 'waiting'));
  });

  test('a room may not skip placing', async () => {
    await given(waitingRoom());
    await assertFails(setStatus(HOST, 'battle', { turn: HOST }));
  });

  test('anyone else may not change it', async () => {
    await given(battleRoom());
    await assertFails(ref(STRANGER, 'status').set('finished'));
  });
});

describe('shots', () => {
  test('the player whose turn it is may fire', async () => {
    await given(battleRoom(HOST));
    await assertSucceeds(ref(HOST, 'shots/s000').set(shot(HOST)));
  });

  test('the other player may not fire out of turn', async () => {
    await given(battleRoom(HOST));
    await assertFails(ref(GUEST, 'shots/s000').set(shot(GUEST)));
  });

  test('a shot is fired only in their own name', async () => {
    await given(battleRoom(HOST));
    await assertFails(ref(HOST, 'shots/s000').set(shot(GUEST)));
  });

  test('no one fires before the battle starts', async () => {
    await given(placingRoom({ turn: HOST }));
    await assertFails(ref(HOST, 'shots/s000').set(shot(HOST)));
  });

  test('a fired shot may not be fired over', async () => {
    await given(battleRoom(HOST, { s000: shot(HOST) }));
    await assertFails(ref(HOST, 'shots/s000').set(shot(HOST, { row: 0 })));
  });

  test('a shot lands on the board', async () => {
    await given(battleRoom(HOST));
    for (const [row, column] of [[-1, 0], [10, 0], [0, 10], [0, -1]]) {
      await assertFails(ref(HOST, 'shots/s000').set(shot(HOST, { row, column })));
    }
  });

  test('shots are numbered as the app numbers them', async () => {
    await given(battleRoom(HOST));
    await assertFails(ref(HOST, 'shots/0').set(shot(HOST)));
    await assertFails(ref(HOST, 'shots/s1').set(shot(HOST)));
  });

  test('a shot keeps to its own fields', async () => {
    await given(battleRoom(HOST));
    await assertFails(ref(HOST, 'shots/s000').set(shot(HOST, { note: 'x' })));
  });
});

describe('answers', () => {
  const room = () => battleRoom(HOST, { s000: shot(HOST) });

  test('the player fired at answers the shot', async () => {
    await given(room());
    await assertSucceeds(ref(GUEST, 'shots/s000/result').set('hit'));
  });

  test('the shooter may not answer their own shot', async () => {
    await given(room());
    await assertFails(ref(HOST, 'shots/s000/result').set('sunk'));
  });

  test('an answer is given once', async () => {
    await given(battleRoom(HOST, { s000: shot(HOST, { result: 'miss' }) }));
    await assertFails(ref(GUEST, 'shots/s000/result').set('hit'));
  });

  test('an answer is a miss, a hit or a sinking', async () => {
    await given(room());
    await assertFails(ref(GUEST, 'shots/s000/result').set('maybe'));
  });

  test('a sunk ship is named in full', async () => {
    await given(room());
    await assertFails(ref(GUEST, 'shots/s000/sunkShip').set({ id: 1 }));
    await assertSucceeds(
      ref(GUEST, 'shots/s000').update({
        result: 'sunk',
        sunkShip: { id: 1, row: 3, column: 4, length: 1, orientation: 'horizontal' },
      }),
    );
  });

  test('anyone else may not answer', async () => {
    await given(room());
    await assertFails(ref(STRANGER, 'shots/s000/result').set('miss'));
  });
});

describe('the turn', () => {
  const room = (result = undefined) =>
    battleRoom(HOST, { s000: shot(HOST, result && { result }) });

  const answerMiss = (uid) =>
    ref(uid).update({
      'shots/s000/result': 'miss',
      turn: uid,
      missAt: 's000',
    });

  test('a miss, answered, hands the turn to the one fired at', async () => {
    await given(room());
    await assertSucceeds(answerMiss(GUEST));
  });

  test('a hit keeps the turn where it is', async () => {
    await given(room());
    await assertFails(
      ref(GUEST).update({
        'shots/s000/result': 'hit',
        turn: GUEST,
        missAt: 's000',
      }),
    );
  });

  test('the turn may not be taken without a miss', async () => {
    await given(battleRoom(HOST));
    await assertFails(ref(GUEST, 'turn').set(GUEST));
  });

  test('a miss passes the turn only once', async () => {
    await given(room('miss'));
    await assertFails(ref(GUEST).update({ turn: GUEST, missAt: 's000' }));
  });

  test('the shooter may not hand the turn to themselves', async () => {
    await given(room());
    await assertFails(answerMiss(HOST));
  });
});

describe('fleets', () => {
  const fleet = [{ id: 0, row: 0, column: 0, length: 1, orientation: 'horizontal' }];

  test('each player reveals their own fleet once the battle is over', async () => {
    await given(placingRoom({ status: 'finished', turn: HOST }));
    await assertSucceeds(ref(HOST, `fleets/${HOST}`).set(fleet));
    await assertSucceeds(ref(GUEST, `fleets/${GUEST}`).set(fleet));
  });

  test('no fleet is revealed during the battle', async () => {
    await given(battleRoom(HOST));
    await assertFails(ref(HOST, `fleets/${HOST}`).set(fleet));
  });

  test("no one reveals someone else's fleet", async () => {
    await given(placingRoom({ status: 'finished', turn: HOST }));
    await assertFails(ref(HOST, `fleets/${GUEST}`).set(fleet));
  });

  test('a revealed fleet stays as it was', async () => {
    await given(
      placingRoom({ status: 'finished', turn: HOST, fleets: { [HOST]: fleet } }),
    );
    await assertFails(ref(HOST, `fleets/${HOST}`).set([]));
  });
});

describe('ready and presence', () => {
  for (const key of ['ready', 'presence']) {
    test(`a player sets only their own ${key}`, async () => {
      await given(placingRoom());
      await assertSucceeds(ref(GUEST, `${key}/${GUEST}`).set(true));
      await assertFails(ref(GUEST, `${key}/${HOST}`).set(true));
    });

    test(`anyone else may not set ${key}`, async () => {
      await given(placingRoom());
      await assertFails(ref(STRANGER, `${key}/${STRANGER}`).set(true));
    });

    test(`${key} is true or false`, async () => {
      await given(placingRoom());
      await assertFails(ref(GUEST, `${key}/${GUEST}`).set('yes'));
    });
  }
});

describe('leaving', () => {
  test('either player may delete the room', async () => {
    await given(battleRoom());
    await assertSucceeds(ref(GUEST).remove());
    await given(battleRoom());
    await assertSucceeds(ref(HOST).remove());
  });

  test('anyone else may not', async () => {
    await given(battleRoom());
    await assertFails(ref(STRANGER).remove());
  });

  test('once deleted, a room refuses its former players', async () => {
    await given(battleRoom());
    await ref(GUEST).remove();
    await assertFails(ref(HOST, 'shots/s000').set(shot(HOST)));
    await assertFails(ref(HOST, `presence/${HOST}`).set(true));
  });
});
