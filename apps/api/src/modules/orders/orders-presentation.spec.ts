import { OrdersService } from './orders.service';
import { user_role_type } from '@prisma/client';

describe('T-215 owned order reference-card projection', () => {
  for (const role of ['VENDOR', 'CUSTOMER'] as user_role_type[]) {
    it(`${role} keeps ownership/filter/paging and only Vendor gets contact fields`, async () => {
      const row = {
        id: 'synthetic-order', order_no: 'SYN-001', vendor_id: 'synthetic-vendor',
        status: 'NEW', version: 1, delivery_date: new Date('2026-12-24T00:00:00Z'),
        time_slot: 'AM', total_paise: 12345, payment_mode: 'POD_CASH',
        payment_status: 'UNPAID', source: 'APP', created_at: new Date('2026-12-23T05:00:00Z'),
        customer: { name: 'Synthetic Customer', mobile: '+919000000000' },
        items: [{ product_name_snapshot: 'Synthetic Product', qty: 2 }],
      };
      const tx = {
        users: {findUnique: jest.fn().mockResolvedValue({status:'ACTIVE', active_role:role, roles:[{role}]})},
        vendors: {findUnique: jest.fn().mockResolvedValue({id:'synthetic-vendor', is_suspended:false})},
        orders: {findMany: jest.fn().mockResolvedValue([row]), count: jest.fn().mockResolvedValue(53)},
      };
      const db = {$transaction: jest.fn().mockImplementation((run: (value: typeof tx) => unknown) => run(tx))};
      const service = new OrdersService(db as never, {} as never, {} as never, {} as never,
          {} as never, {} as never, {} as never, {} as never, {} as never);
      const result = await service.list('synthetic-user', role,
          {status:'NEW', q:'Synthetic', date:'2026-12-24', limit:20, offset:40});
      const query = tx.orders.findMany.mock.calls[0][0];
      expect(query.where).toMatchObject(role === 'VENDOR'
          ? {vendor_id:'synthetic-vendor', status:{in:['NEW']}}
          : {customer:{user_id:'synthetic-user'}, status:{in:['NEW']}});
      expect(query).toMatchObject({take:20, skip:40, orderBy:[{created_at:'desc'},{id:'desc'}],
        include:{customer:{select:{name:true,mobile:true}}}});
      expect(query.where.OR).toHaveLength(2);
      expect(result.total).toBe(53);
      expect(result.items[0]).toMatchObject({orderNo:'SYN-001', totalPaise:'12345', itemSummary:['Synthetic Product × 2']});
      if (role === 'VENDOR') expect(result.items[0]).toMatchObject({customerDisplayName:'Synthetic Customer', customerDisplayMobile:'+919000000000'});
      else {
        expect(result.items[0]).not.toHaveProperty('customerDisplayName');
        expect(result.items[0]).not.toHaveProperty('customerDisplayMobile');
      }
    });
  }
});
