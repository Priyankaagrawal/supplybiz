'use client';
import { usePathname } from 'next/navigation';
export type AdminDestination = { href: string; label: string };
export function AdminNavigation({ items }: { items: AdminDestination[] }) {
 const pathname = usePathname();
 return <nav aria-label="Admin navigation" className="grid gap-1">{items.map(({href,label}) => {
  const active = href === '/' ? pathname === '/' : pathname === href || pathname.startsWith(`${href}/`);
  return <a key={href} href={href} aria-current={active ? 'page' : undefined}
   className={`flex min-h-12 items-center gap-3 rounded-xl px-4 py-3 text-sm font-bold no-underline ${active ? 'bg-brand-strong text-white shadow-lg' : 'text-brand-cream hover:bg-white/10 hover:text-white'}`}>
   <span aria-hidden="true" className={`h-2 w-2 shrink-0 rounded-full ${active ? 'bg-white' : 'bg-brand-coral'}`} />{label}</a>;
 })}</nav>;
}
