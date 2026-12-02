import { pilotPassed, uatCapability } from './uat-safety';

describe('T-178 UAT harness boundaries', () => {
  const secret = 'a'.repeat(64);
  it('requires the exact run capability, without coercion or malformed input', () => {
    expect(uatCapability(secret, secret)).toBe(true);
    for (const value of [undefined, null, {}, ['a'], 'b'.repeat(64), `${secret}\n`, secret.slice(1)]) {
      expect(uatCapability(value, secret)).toBe(false);
    }
  });
  it('cannot declare the pilot complete from a partial or duplicated financial result', () => {
    const state = { orders: 1, delivered: 1, stock: 18, movements: 1,
      debitEntries: 1, debitPaise: '10500', duePaise: '10500' };
    expect(pilotPassed(state)).toBe(true);
    for (const change of [{ orders: 2 }, { delivered: 0 }, { stock: 20 }, { movements: 2 },
      { debitEntries: 2 }, { debitPaise: '10501' }, { duePaise: '0' }]) {
      expect(pilotPassed({ ...state, ...change })).toBe(false);
    }
  });
});
