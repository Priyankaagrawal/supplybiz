import type { ReactNode } from 'react';
import './globals.css';
export const metadata = { title: 'Supply Biz Admin' };
export default function Layout({ children }: { children: ReactNode }) {
 return <html lang="en"><body className="bg-brand-cream font-sans text-brand-navy antialiased"><header className="border-b border-brand-line bg-brand-navy px-4 py-5 text-white sm:px-8"><div className="mx-auto max-w-7xl text-xl font-bold">Supply Biz Admin</div></header><main className="admin-content mx-auto max-w-7xl p-4 sm:p-8">{children}</main></body></html>;
}
