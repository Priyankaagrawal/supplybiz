import { user_role_type } from '@prisma/client';

// Server-owned English templates: no names, amounts, addresses or KYC/bank fields.
export const eventTemplates = {
  KYC_STATUS: ['VENDOR', 'SYSTEM', 'KYC status updated', '/vendor/onboarding/status'],
  SECURITY: [null, 'SYSTEM', 'Account security update', '/common/settings'],
  ORDER_NEW: ['VENDOR', 'ORDERS', 'New order', '/vendor/orders/'],
  STOCK_LOW: ['VENDOR', 'SYSTEM', 'Stock running low', '/vendor/products'],
  ORDER_CANCELLED: ['VENDOR', 'ORDERS', 'Order cancelled', '/vendor/orders/'],
  SUBSCRIPTION_REQUEST: ['VENDOR', 'ORDERS', 'Subscription request', '/vendor/customers/subscriptions/'],
  PAYMENT_CLAIM: ['VENDOR', 'PAYMENTS', 'Payment claim received', '/vendor/khata/'],
  PLAN_EXPIRING: ['VENDOR', 'SYSTEM', 'Plan expiring', '/vendor/plans'],
  PLAN_EXPIRED: ['VENDOR', 'SYSTEM', 'Plan expired', '/vendor/plans'],
  ORDER_ACCEPTED: ['CUSTOMER', 'ORDERS', 'Order accepted', '/customer/orders/'],
  ORDER_CANCELLED_CUSTOMER: ['CUSTOMER', 'ORDERS', 'Order cancelled', '/customer/orders/'],
  ORDER_REJECTED: ['CUSTOMER', 'ORDERS', 'Order rejected', '/customer/orders/'],
  OUT_FOR_DELIVERY: ['CUSTOMER', 'ORDERS', 'Order out for delivery', '/customer/orders/'],
  ORDER_DELIVERED: ['CUSTOMER', 'ORDERS', 'Order delivered', '/customer/orders/'],
  DELIVERY_FAILED: ['CUSTOMER', 'ORDERS', 'Delivery update', '/customer/orders/'],
  PAYMENT_RECORDED: ['CUSTOMER', 'PAYMENTS', 'Payment recorded', '/customer/khata/'],
  PAYMENT_CLAIM_CONFIRMED: ['CUSTOMER', 'PAYMENTS', 'Payment claim confirmed', '/customer/khata/'],
  PAYMENT_CLAIM_REJECTED: ['CUSTOMER', 'PAYMENTS', 'Payment claim rejected', '/customer/khata/'],
  SUBSCRIPTION_APPROVED: ['CUSTOMER', 'ORDERS', 'Subscription approved', '/customer/subscriptions/'],
  SUBSCRIPTION_RENEWED: ['CUSTOMER', 'ORDERS', 'Subscription renewed', '/customer/subscriptions/'],
  SUBSCRIPTION_PAUSED: ['CUSTOMER', 'ORDERS', 'Subscription paused', '/customer/subscriptions/'],
  SUBSCRIPTION_REJECTED: ['CUSTOMER', 'ORDERS', 'Subscription rejected', '/customer/subscriptions/'],
  SUBSCRIPTION_RESUMED: ['CUSTOMER', 'ORDERS', 'Subscription resumed', '/customer/subscriptions/'],
  SUBSCRIPTION_CANCELLED: ['CUSTOMER', 'ORDERS', 'Subscription cancelled', '/customer/subscriptions/'],
  SUBSCRIPTION_SKIPPED: ['CUSTOMER', 'ORDERS', 'Subscription delivery skipped', '/customer/subscriptions/'],
  SUBSCRIPTION_UPDATED: ['CUSTOMER', 'ORDERS', 'Subscription updated', '/customer/subscriptions/'],
  SUBSCRIPTION_CHANGED_VENDOR: ['VENDOR', 'ORDERS', 'Subscription updated', '/vendor/customers/subscriptions/'],
  VENDOR_HOLIDAY: ['CUSTOMER', 'SYSTEM', 'Vendor holiday', '/customer/subscriptions'],
  VENDOR_DELIVERY_PAUSED: ['CUSTOMER', 'SYSTEM', 'Vendor deliveries paused', '/customer/subscriptions'],
  VENDOR_DELIVERY_RESUMED: ['CUSTOMER', 'SYSTEM', 'Vendor deliveries resumed', '/customer/subscriptions'],
  DELIVERY_UPDATE: ['VENDOR', 'DELIVERY', 'Delivery update', '/vendor/deliveries'],
} as const;
export type NotificationEvent = { recipientId: string; role: user_role_type; type: keyof typeof eventTemplates;
  sourceKey: string; entityId?: string };
export const mandatoryNotification = (type: string) => type === 'KYC_STATUS' || type === 'SECURITY';
