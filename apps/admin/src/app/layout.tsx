import type { ReactNode } from 'react';
import { cookies } from 'next/headers';
import localFont from 'next/font/local';
import { adminViewer } from '../lib/viewer';
import { AdminNavigation, type AdminDestination } from './admin-navigation';
import { MilkMark } from './admin-ui';
import './globals.css';
export const metadata = { title: 'Supply Biz Admin' };
const manrope = localFont({src:'./fonts/Manrope-Variable.ttf', display:'swap', variable:'--font-manrope', weight:'400 800'});
const destinations = [
 ['dashboard.read','/dashboard','Dashboard'], ['kyc.review','/kyc','Manual KYC review'],
 ['vendors.read','/vendors','Vendors'], ['customers.read','/customers','Customers'],
 ['categories.manage','/categories','Categories'], ['plans.manage','/plans','Plans and assignments'],
 ['reports.export','/reports','Reports'], ['cms.manage','/cms','Help and legal content'],
 ['config.manage','/config','App configuration'], ['admins.manage','/admins','Admin accounts'],
 ['privacy.manage','/privacy','Privacy requests'], ['audit.read','/audit-logs','Audit logs'],
] as const;
export default async function Layout({ children }: { children: ReactNode }) {
 const token = (await cookies()).get('sb_admin')?.value;
 const viewer = token ? await adminViewer(token).catch(() => undefined) : undefined;
 const items: AdminDestination[] = viewer ? [{href:'/',label:'Workspace'}, ...destinations
  .filter(([permission]) => viewer.permissions.includes(permission))
  .map(([,href,label]) => ({href,label}))] : [];
 return <html lang="en"><body className={`${manrope.variable} bg-brand-cream font-sans text-sm leading-[1.5] text-brand-navy antialiased`}>
 {viewer ? <div className="min-h-screen lg:grid lg:grid-cols-[252px_minmax(0,1fr)]">
  <aside className="bg-gradient-to-b from-brand-navy to-[#1D2B37] px-3 py-6 text-white lg:sticky lg:top-0 lg:h-screen lg:overflow-y-auto">
   <div className="mb-6 flex items-center gap-3 border-b border-white/10 px-3 pb-6 text-xl font-extrabold"><MilkMark className="h-11 w-9"/>Supply Biz</div>
   <div className="hidden lg:block"><AdminNavigation items={items} /></div>
   <details className="lg:hidden"><summary className="min-h-12 cursor-pointer px-3 py-3 font-bold">Admin navigation</summary><AdminNavigation items={items} /></details>
  </aside>
  <div className="min-w-0"><header className="flex min-h-20 flex-wrap items-center justify-between gap-3 border-b border-brand-line bg-white px-6 py-4">
   <a href="/" className="text-sm font-semibold text-brand-muted">Supply Biz / Admin workspace</a><span className="flex items-center gap-3 text-sm font-bold"><span className="grid h-10 w-10 place-items-center rounded-full bg-brand-peach text-brand-strong" aria-hidden="true">SB</span>{viewer.role}</span>
  </header><main className="admin-content mx-auto max-w-7xl p-4 sm:p-6">{children}</main></div>
 </div> : <div className="admin-auth min-h-screen lg:grid lg:grid-cols-[1.1fr_1fr]">
  <aside className="relative hidden overflow-hidden bg-gradient-to-br from-[#EE7A57] via-brand-coral to-[#D8573A] p-16 text-brand-navy lg:flex lg:flex-col lg:justify-center">
   <div aria-hidden="true" className="absolute -right-20 -top-20 h-96 w-96 rounded-full bg-white/15" />
   <div className="relative"><MilkMark className="mb-8 h-36 w-28"/><p className="text-[40px] font-extrabold text-white">Supply Biz Admin</p><p className="mt-4 max-w-lg text-[17px] text-white">Manage vendors, customers, orders and payments from one place.</p></div>
  </aside><main className="admin-content flex min-h-screen items-center justify-center p-5 sm:p-8"><div className="w-full max-w-[400px]">{children}</div></main>
 </div>}
 </body></html>;
}
