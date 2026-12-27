import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createElement } from 'react';
import { renderToStaticMarkup } from 'react-dom/server';
import { VendorLifecycleBadges } from '../src/app/vendor-lifecycle-badges';
void test('T-222 admin renders coexisting trial, incomplete profile and pending KYC labels',()=>{
  const html=renderToStaticMarkup(createElement(VendorLifecycleBadges,{statuses:['REGISTERED','MOBILE_VERIFIED','PROFILE_INCOMPLETE','TRIAL_ACTIVE','KYC_PENDING']}));
  for(const label of ['Registered','Mobile Verified','Profile Incomplete','Trial Active','KYC Pending'])assert.ok(html.includes(label));
  assert.ok(!html.includes('KYC Approved'));
});
void test('T-222 paid-plan status does not manufacture KYC approval',()=>{
  const html=renderToStaticMarkup(createElement(VendorLifecycleBadges,{statuses:['SUBSCRIPTION_ACTIVE','KYC_REJECTED']}));
  assert.ok(html.includes('Subscription Active'));assert.ok(html.includes('KYC Rejected'));assert.ok(!html.includes('KYC Approved'));
});
void test('T-222 missing legacy lifecycle labels do not crash the admin page',()=>assert.equal(renderToStaticMarkup(createElement(VendorLifecycleBadges,{})),''));
