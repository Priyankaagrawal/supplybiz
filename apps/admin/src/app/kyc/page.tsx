import { AdminPageHeader, AdminPanel } from '../admin-ui';
// S-A-03 / FR-402 / T-151
import { cookies } from 'next/headers';
import { redirect } from 'next/navigation';
import Link from 'next/link';
import { api } from '../../lib/api';
export const dynamic = 'force-dynamic';
export default async function KycQueue({ searchParams }: { searchParams: Promise<{ beforeId?: string }> }) {
 const token = (await cookies()).get('sb_admin')?.value;
 if (!token) redirect('/login');
 const client = api(token), query = await searchParams;
 let me;
 try { me = await client.GET('/api/v1/admin/auth/me'); }
 catch { return <p role="alert">KYC service unavailable. Reload to try again.</p>; }
 if (me.response.status === 401) redirect('/login?error=expired');
 if (!me.data?.permissions.includes('kyc.review')) return <p role="alert">You do not have permission to review KYC.</p>;
 let result;
 try { result = await client.GET('/api/v1/admin/kyc', { params: { query: { beforeId: query.beforeId } } }); }
 catch { return <p role="alert">KYC service unavailable. Reload to try again.</p>; }
 const page = result.data, last = page?.items.at(-1);
 return <><AdminPageHeader title="Manual KYC queue" subtitle="Review submitted documents and business verification." actions={<Link href="/">Admin workspace</Link>} />
 <AdminPanel>
 <p className="my-4">Oldest submissions first. Verification method: MANUAL_REVIEW. Provider checks: NOT_RUN.</p>
 {!page ? <p role="alert">Could not load this queue. <Link className="inline-flex min-h-12 items-center underline" href="/kyc">Retry from first page</Link></p>
 : page.items.length === 0 ? <p>No cases await manual review.</p>
 : <div className="table-scroll"><table><caption className="sr-only">Manual KYC queue</caption><thead><tr><th scope="col">Case</th><th scope="col">Vendor</th><th scope="col">Status</th><th scope="col">Submitted (UTC)</th></tr></thead><tbody>{page.items.map(row => <tr key={row.id}>
 <td><Link prefetch={false} className="inline-flex min-h-12 items-center break-words font-bold" href={`/kyc/${row.id}`}>Review case {row.id}</Link></td>
 <td className="break-all">{row.vendorId}</td><td><span className="rounded-full bg-brand-peach px-3 py-1 text-sm font-bold text-brand-strong">{row.status}</span></td><td><time dateTime={row.submittedAt}>{row.submittedAt}</time></td>
 </tr>)}</tbody></table></div>}
 {page?.hasMore && last && <Link prefetch={false} className="my-4 inline-flex min-h-12 items-center underline" href={`/kyc?beforeId=${encodeURIComponent(last.id)}`}>Next cases</Link>}
 </AdminPanel></>;
}
