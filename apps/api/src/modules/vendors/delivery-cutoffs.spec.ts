import { cutoffForSlot, readSlotCutoffs, sameDaySlots, slotCutoffsValid } from './delivery-cutoffs';
const slots = ['07:00-09:00', '17:00-19:00'];
const cutoffs = [{ timeSlot: slots[0], cutoff: '06:00' }, { timeSlot: slots[1], cutoff: '16:00' }];
describe('Vendor-specific same-day slot cutoffs', () => {
  it('closes each slot exactly at its own cutoff without closing the later slot', () => {
    expect(sameDaySlots(slots, cutoffs, null, '05:59:59')).toEqual(slots);
    expect(sameDaySlots(slots, cutoffs, null, '06:00:00')).toEqual([slots[1]]);
    expect(sameDaySlots(slots, cutoffs, null, '15:59:59')).toEqual([slots[1]]);
    expect(sameDaySlots(slots, cutoffs, null, '16:00:00')).toEqual([]);
  });
  it('retains legacy shared cutoff and uses it only for slots without overrides', () => {
    expect(sameDaySlots(slots, [], '21:00:00', '20:59:59')).toEqual(slots);
    expect(sameDaySlots(slots, [], '21:00:00', '21:00:00')).toEqual([]);
    expect(cutoffForSlot(slots[0], cutoffs, '21:00')).toBe('06:00');
    expect(cutoffForSlot(slots[1], [cutoffs[0]], '15:00')).toBe('15:00');
    expect(sameDaySlots(slots, [], null, '00:00:00')).toEqual([]);
  });
  it('requires valid, unique configured slots and a cutoff before each slot starts', () => {
    expect(slotCutoffsValid(slots, cutoffs)).toBe(true);
    for (const rows of [[cutoffs[0], cutoffs[0]], [{ timeSlot: '08:00-09:00', cutoff: '06:00' }],
      [{ timeSlot: slots[0], cutoff: '07:00' }], [{ timeSlot: slots[0], cutoff: '24:00' }]]) {
      expect(slotCutoffsValid(slots, rows)).toBe(false);
    }
    expect(readSlotCutoffs([])).toEqual([]);
    expect(readSlotCutoffs(cutoffs)).toEqual(cutoffs);
  });
});
