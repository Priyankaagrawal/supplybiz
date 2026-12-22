import type { ReactNode } from 'react';

export function MilkMark({ className = 'h-12 w-12' }: { className?: string }) {
 return <svg aria-hidden="true" className={className} viewBox="0 0 100 120" fill="none"><path d="M14 14h72l-9 92H25z" fill="#C7EEF8"/><path d="M22 40h56l-6 58H28z" fill="#F8F8FF"/><path d="M73 23 62 90" stroke="white" strokeWidth="7" strokeLinecap="round"/><path d="M14 14h72" stroke="#A8DFEF" strokeWidth="5" strokeLinecap="round"/></svg>;
}

export function AdminIcon({ name, className = 'h-5 w-5' }: { name: string; className?: string }) {
 const path = name.includes('dashboard') || name === '/' ? 'M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z'
  : name.includes('vendors') ? 'M3 10h18L19 4H5zM5 10v10h14V10M9 20v-6h6v6'
  : name.includes('customers') || name.includes('admins') ? 'M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8M22 21v-2a4 4 0 0 0-3-3.9M16 3a4 4 0 0 1 0 8'
  : name.includes('kyc') || name.includes('privacy') ? 'M12 3 3 7v6c0 5 9 9 9 9s9-4 9-9V7zM8 12l3 3 5-6'
  : name.includes('reports') ? 'M4 20V10M10 20V4M16 20v-7M22 20H2'
  : name.includes('plans') ? 'M3 5h18v14H3zM3 10h18M7 15h4'
  : name.includes('categories') ? 'M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z'
  : 'M5 3h14v18H5zM8 8h8M8 12h8M8 16h5';
 return <svg aria-hidden="true" className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinejoin="round" strokeLinecap="round"><path d={path}/></svg>;
}

export function AdminPageHeader({ title, subtitle, actions }: { title: string; subtitle?: string; actions?: ReactNode }) {
 return <div className="flex flex-wrap items-end justify-between gap-3"><div><h1>{title}</h1>{subtitle && <p className="mt-1 max-w-3xl text-brand-muted">{subtitle}</p>}</div>{actions && <div className="flex flex-wrap items-center gap-2 [&>a]:inline-flex [&>a]:min-h-12 [&>a]:items-center">{actions}</div>}</div>;
}

export function AdminPanel({ title, children, className = '' }: { title?: string; children: ReactNode; className?: string }) {
 return <section className={`admin-panel ${className}`}>{title && <h2 className="!mt-0 !text-[15px] !font-extrabold">{title}</h2>}{children}</section>;
}

export function AdminBadge({ children, good = false }: { children: ReactNode; good?: boolean }) {
 return <span className={`inline-flex rounded-[10px] px-2.5 py-1 text-xs font-bold ${good ? 'bg-[#D8F0D8] text-[#1E7A39]' : 'bg-brand-peach text-brand-strong'}`}>{children}</span>;
}
