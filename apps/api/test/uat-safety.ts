import { timingSafeEqual } from 'node:crypto';

export function uatCapability(value: unknown, expected: string): boolean {
  return typeof value === 'string' && /^[a-f0-9]{64}$/.test(value) &&
    /^[a-f0-9]{64}$/.test(expected) && timingSafeEqual(Buffer.from(value), Buffer.from(expected));
}

export type PilotState = { orders: number; delivered: number; stock: number;
  movements: number; debitEntries: number; debitPaise: string; duePaise: string };
export function pilotPassed(state: PilotState): boolean {
  return state.orders === 1 && state.delivered === 1 && state.stock === 18 &&
    state.movements === 1 && state.debitEntries === 1 &&
    state.debitPaise === '10500' && state.duePaise === '10500';
}
