import { registrationMonthEnd, registrationTrialEnd } from './registration-plan.service';

describe('T-222 new registration trial',()=>{
  it.each(['2026-01-31T05:12:01.123Z','2028-02-01T00:00:00Z','2026-12-26T10:00:00Z'])('lasts exactly 30 days from %s',(start)=>{
    const now=new Date(start);expect(registrationTrialEnd(now).getTime()-now.getTime()).toBe(30*86400000);
  });
});

describe('T-211 one calendar month in IST', () => {
  it.each([
    ['2026-01-31T05:12:01.123Z', '2026-02-28T05:12:01.123Z'],
    ['2028-01-31T05:12:01.123Z', '2028-02-29T05:12:01.123Z'],
    ['2026-12-22T11:00:00.000Z', '2027-01-22T11:00:00.000Z'],
    // Jan 31 in IST, although the UTC date is Jan 30.
    ['2026-01-30T20:00:00.000Z', '2026-02-27T20:00:00.000Z'],
  ])('%s ends at %s', (start, end) => {
    expect(registrationMonthEnd(new Date(start)).toISOString()).toBe(end);
  });
});
