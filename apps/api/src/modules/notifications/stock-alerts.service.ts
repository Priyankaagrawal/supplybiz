import { ForbiddenException, Injectable, OnModuleInit } from '@nestjs/common';
import { z } from 'zod';
import { OutboxDispatcherService } from '../../outbox/outbox-dispatcher.service';
import { LOW_STOCK_THRESHOLD } from '../catalog/catalog.service';
import { PlanEntitlementsService } from '../plans/plan-entitlements.service';
import { PLAN_FEATURES } from '../plans/plan-policy';
import { NotificationsService } from './notifications.service';

const payloadSchema = z.object({
  vendorId: z.string().uuid(), productId: z.string().uuid(), stockQty: z.number().int().nonnegative(),
  threshold: z.literal(LOW_STOCK_THRESHOLD), requiredFeature: z.literal('STOCK_ALERTS'),
  minimumPlan: z.literal('BUSINESS'), productVersion: z.number().int().positive(),
}).strict();

/** FR-101 / T-032: consume the persisted catalog event in the worker transaction. */
@Injectable()
export class StockAlertsService implements OnModuleInit {
  constructor(private readonly dispatcher: OutboxDispatcherService,
    private readonly plans: PlanEntitlementsService, private readonly notifications: NotificationsService) {}

  onModuleInit() {
    this.dispatcher.register('STOCK_LOW', async (event, tx) => {
      const input = payloadSchema.parse(event.payload);
      if (event.aggregate_type !== 'PRODUCT' || event.aggregate_id !== input.productId) {
        throw new Error('STOCK_EVENT_INVALID');
      }
      const vendor = await tx.vendors.findUnique({ where: { id: input.vendorId } });
      if (!vendor) return { skipped: 1 };
      // Resolve under the same vendor lock as plan changes; never trust minimumPlan in payload.
      let entitlement;
      try { entitlement = await this.plans.resolve(tx, vendor.id); }
      catch (error) {
        if (error instanceof ForbiddenException &&
          (error.getResponse() as { code?: string }).code === 'VENDOR_SUSPENDED') return { skipped: 1 };
        throw error;
      }
      if (!entitlement.active || !entitlement.assignment ||
        !PLAN_FEATURES[entitlement.assignment.plan.code].includes('STOCK_ALERTS')) return { skipped: 1 };
      const product = await tx.products.findFirst({ where: { id: input.productId, vendor_id: vendor.id,
        deleted_at: null, is_active: true } });
      // Do not notify stale events after a restock or product removal.
      if (!product || product.stock_qty > LOW_STOCK_THRESHOLD) return { skipped: 1 };
      const id = await this.notifications.enqueue(tx, { recipientId: vendor.user_id, role: 'VENDOR',
        type: 'STOCK_LOW', sourceKey: `stock-low:${event.id}`, entityId: product.id });
      return { notified: id ? 1 : 0 };
    });
  }
}
