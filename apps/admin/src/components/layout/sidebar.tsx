'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useState } from 'react';
import { Flag, LayoutDashboard, Menu, Radio, Settings, Users, X } from 'lucide-react';
import type { NavIcon } from '@/lib/auth/rbac';
import { SoulWordmark } from '../brand/soul-logo';

const ICONS: Record<NavIcon, typeof LayoutDashboard> = {
  overview: LayoutDashboard,
  users: Users,
  rooms: Radio,
  reports: Flag,
  settings: Settings,
};

export interface SidebarItem {
  href: string;
  label: string;
  icon: NavIcon;
}

interface Props {
  items: SidebarItem[];
  tagline: string;
  consoleLabel: string;
  openLabel: string;
  closeLabel: string;
  footer: React.ReactNode;
}

export function Sidebar({ items, tagline, consoleLabel, openLabel, closeLabel, footer }: Props) {
  const pathname = usePathname();
  const [open, setOpen] = useState(false);
  const isActive = (href: string) => (href === '/' ? pathname === '/' : pathname.startsWith(href));

  const nav = (
    <nav aria-label={consoleLabel} className="flex flex-1 flex-col gap-1">
      {items.map((item) => {
        const Icon = ICONS[item.icon];
        const active = isActive(item.href);
        return (
          <Link
            key={item.href}
            href={item.href}
            onClick={() => setOpen(false)}
            aria-current={active ? 'page' : undefined}
            className={`flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition ${
              active
                ? 'soul-gradient text-soul-text shadow-[inset_0_0_0_1px_rgb(230_199_122/0.25)]'
                : 'text-soul-muted hover:bg-soul-card hover:text-soul-text'
            }`}
          >
            <Icon size={18} aria-hidden className={active ? 'text-soul-gold' : undefined} />
            {item.label}
          </Link>
        );
      })}
    </nav>
  );

  return (
    <>
      {/* Mobile top bar */}
      <div className="sticky top-0 z-30 flex items-center justify-between border-b border-soul-border bg-soul-bg/90 px-4 py-3 backdrop-blur lg:hidden">
        <SoulWordmark />
        <button
          type="button"
          onClick={() => setOpen(true)}
          aria-label={openLabel}
          aria-expanded={open}
          className="rounded-lg border border-soul-border p-2 text-soul-muted"
        >
          <Menu size={20} aria-hidden />
        </button>
      </div>

      {/* Mobile drawer */}
      {open ? (
        <div className="fixed inset-0 z-40 lg:hidden" role="dialog" aria-modal="true">
          <button
            type="button"
            className="absolute inset-0 bg-black/60"
            aria-label={closeLabel}
            onClick={() => setOpen(false)}
          />
          <aside className="absolute inset-y-0 start-0 flex w-72 flex-col gap-6 border-e border-soul-border bg-soul-bg2 p-5">
            <div className="flex items-center justify-between">
              <SoulWordmark tagline={tagline} />
              <button
                type="button"
                onClick={() => setOpen(false)}
                aria-label={closeLabel}
                className="p-1 text-soul-muted"
              >
                <X size={20} aria-hidden />
              </button>
            </div>
            {nav}
            {footer}
          </aside>
        </div>
      ) : null}

      {/* Desktop sidebar */}
      <aside className="sticky top-0 hidden h-dvh w-64 shrink-0 flex-col gap-8 border-e border-soul-border bg-soul-bg2/70 p-5 lg:flex">
        <div>
          <SoulWordmark tagline={tagline} />
          <div className="mt-3 text-xs uppercase tracking-widest text-soul-muted">
            {consoleLabel}
          </div>
        </div>
        {nav}
        {footer}
      </aside>
    </>
  );
}
