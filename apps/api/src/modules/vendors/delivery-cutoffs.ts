/** Same-day ordering only; recurring D-1 change/generation rules are separate. */
export type SlotCutoff = { timeSlot: string; cutoff: string };
const slotPattern = /^(?:[01]\d|2[0-3]):[0-5]\d-(?:[01]\d|2[0-3]):[0-5]\d$/;
const timePattern = /^(?:[01]\d|2[0-3]):[0-5]\d$/;
export function readSlotCutoffs(value: unknown): SlotCutoff[] {
  if (!Array.isArray(value)) return [];
  return value.flatMap((row: unknown) => {
    if (!row || typeof row !== 'object') return [];
    const entry = row as Record<string, unknown>;
    return typeof entry.timeSlot === 'string' && typeof entry.cutoff === 'string' &&
      slotPattern.test(entry.timeSlot) && timePattern.test(entry.cutoff)
      ? [{ timeSlot: entry.timeSlot, cutoff: entry.cutoff }] : [];
  });
}
export function slotCutoffsValid(slots: string[], entries: SlotCutoff[]): boolean {
  return entries.length <= 12 && new Set(entries.map(e => e.timeSlot)).size === entries.length &&
    entries.every(e => slots.includes(e.timeSlot) && slotPattern.test(e.timeSlot) &&
      timePattern.test(e.cutoff) && e.cutoff < e.timeSlot.slice(0, 5));
}
export function cutoffForSlot(slot: string, entries: SlotCutoff[], shared: string | null): string | null {
  return entries.find(e => e.timeSlot === slot)?.cutoff ?? shared;
}
export function sameDaySlots(slots: string[], entries: SlotCutoff[], shared: string | null, time: string): string[] {
  return slots.filter(slot => {
    const cutoff = cutoffForSlot(slot, entries, shared);
    return cutoff !== null && time < cutoff;
  });
}
