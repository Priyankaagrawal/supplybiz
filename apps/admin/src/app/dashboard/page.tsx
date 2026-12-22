import { AdminPageHeader, AdminPanel, AdminIcon } from '../admin-ui';
import { cookies } from 'next/headers';
import { redirect } from 'next/navigation';
import { api } from '../../lib/api';
import { dashboardMoney, deliverySuccess } from '../../lib/dashboard';
export const dynamic = 'force-dynamic';
export default async function Dashboard() {
 const token = (await cookies()).get('sb_admin')?.value;
 if (!token) redirect('/login');
 let result;
 try { result = await api(token).GET('/api/v1/admin/dashboard'); }
 catch { return <Unavailable />; }
 if (result.response.status === 401) redirect('/login?error=expired');
 if (result.response.status === 403) return <><AdminPageHeader title="Dashboard access denied" /><p role="alert">Your account does not have dashboard permission.</p><a className="inline-flex min-h-12 items-center underline" href="/">Back to workspace</a></>;
 const data = result.data;
 if (!data) return <Unavailable />;
 const metrics = [
  ['Vendor records', String(data.vendorsTotal)], ['Suspended vendors', String(data.vendorsSuspended)],
  ['KYC awaiting manual review', String(data.kycPending)], ['KYC verified vendors', String(data.kycVerified)],
  ['Customer accounts', String(data.customersTotal)], ['Blocked customer accounts', String(data.customersBlocked)],
  ['Recorded orders', String(data.ordersTotal)], ['Delivered orders', String(data.ordersDelivered)], ['Failed orders', String(data.ordersFailed)],
  ['Recorded delivered order value (GMV component)', dashboardMoney(data.recordedGmvPaise)],
  ['Delivery success', deliverySuccess(data.ordersDelivered, data.ordersFailed)],
  ['Audited plan grants', String(data.planAssignmentsTotal)],
  ...(data.recordedPosSalesPaise !== undefined ? [['Recorded quick-sale value', dashboardMoney(data.recordedPosSalesPaise)]] : []),
  ...(data.recordedPlatformSalesPaise !== undefined ? [['Total recorded sales (orders + POS)', dashboardMoney(data.recordedPlatformSalesPaise)]] : []),
 ];
 const updated = new Intl.DateTimeFormat('en-IN', {dateStyle:'medium',timeStyle:'short',timeZone:'Asia/Kolkata'}).format(new Date(data.serverTime));
 const primary = [0,4,6,9], secondary = metrics.filter((_, index) => !primary.includes(index));
 return <><AdminPageHeader title="Dashboard" subtitle={`All-time persisted records. Updated ${updated} IST.`} actions={<><a href="/">Back to workspace</a><a className="inline-flex min-h-12 items-center rounded-xl border border-brand-line bg-white px-4 font-bold" href="/dashboard">Refresh dashboard</a></>}/>
  <dl className="grid grid-cols-1 gap-3 min-[360px]:grid-cols-2 xl:grid-cols-4">{primary.map((index, tile) => {const [label,value]=metrics[index];return <div className={`relative min-w-0 rounded-[20px] p-3 ${['bg-brand-peach','bg-[#D8F0D8]','bg-brand-tint','bg-[#F0E8D8]'][tile]}`} key={label}><span className="absolute right-3 top-3 grid h-9 w-9 place-items-center rounded-xl bg-white/60"><AdminIcon name={['vendors','customers','orders','plans'][tile]}/></span><dt className="max-w-[75%] text-xs font-semibold">{label}</dt><dd className="mt-2 break-words text-[27px] font-extrabold" data-metric={label}>{value}</dd></div>})}</dl>
  <div className="grid items-start gap-3 xl:grid-cols-[1.4fr_1fr]">
    <AdminPanel title="Business overview"><dl className="divide-y divide-brand-line">{secondary.map(([label,value])=><div className="flex flex-wrap items-center justify-between gap-2 py-2" key={label}><dt className="text-sm text-brand-muted">{label}</dt><dd className="text-lg font-extrabold" data-metric={label}>{value}</dd></div>)}</dl></AdminPanel>
    <AdminPanel title="Order delivery overview"><div className="my-6 flex flex-wrap items-end gap-3"><strong className="text-4xl font-extrabold">{data.ordersDelivered}</strong><span className="pb-1 text-brand-muted">delivered of {data.ordersTotal} recorded orders</span></div><progress aria-label="Delivered orders as a share of recorded orders" max={Math.max(1,data.ordersTotal)} value={data.ordersDelivered} className="h-3 w-full overflow-hidden rounded-full accent-brand-coral"/><p className="mt-3 text-xs text-brand-muted">Showing stored order totals.</p></AdminPanel>
  </div>
  <details className="admin-panel"><summary id="metric-definitions" className="min-h-12 cursor-pointer py-3 font-extrabold">Metric definitions</summary>
   <p className="my-3">The delivered-order GMV component sums stored totals of DELIVERED orders, including delivery charges and discounts. It is recorded order value, not money received or platform revenue. Pending, cancelled, rejected and failed orders are excluded. Full platform GMV also includes quick sales. That separate component and the combined total appear when supported by the API; the delivered-order value is not full platform GMV.</p>
   <p className="my-3">Delivery success is delivered orders divided by delivered plus failed orders. In-progress, cancelled and rejected orders are excluded.</p>
   <p className="my-3">Customer accounts have the CUSTOMER role, including blocked and deleted accounts; vendor customer links are not counted as accounts. Vendor and order history is retained. Audited plan grants include historical and superseded assignments, not purchases.</p>
  </details>
  <section aria-labelledby="plan-revenue"><h2 id="plan-revenue" className="text-xl font-semibold">Automated plan revenue</h2><p className="my-3">Unavailable: automated plan billing is not implemented. Plan grants are never counted as paid revenue.</p></section>
 </>;
}
function Unavailable() { return <><AdminPageHeader title="Dashboard" /><p role="alert" className="my-4">Dashboard data is unavailable. No metrics are shown.</p><a className="inline-flex min-h-12 items-center underline" href="/dashboard">Retry dashboard</a><a className="mx-6 inline-flex min-h-12 items-center underline" href="/">Back to workspace</a></>; }
