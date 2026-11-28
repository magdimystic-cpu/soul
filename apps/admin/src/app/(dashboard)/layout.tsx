import { headers } from 'next/headers';
import { LogOut } from 'lucide-react';
import { logoutAction } from '@/app/actions';
import { LanguageSwitch } from '@/components/layout/language-switch';
import { Sidebar } from '@/components/layout/sidebar';
import { navFor } from '@/lib/auth/rbac';
import { requireSession } from '@/lib/auth/server';
import { getI18n } from '@/lib/i18n/server';

export default async function DashboardLayout({ children }: { children: React.ReactNode }) {
  const session = await requireSession();
  const { t, locale } = await getI18n();
  const back = (await headers()).get('x-soul-pathname') ?? '/';
  const items = navFor(session.role).map((item) => ({
    href: item.href,
    icon: item.icon,
    label: t(item.labelKey),
  }));

  const footer = (
    <div className="space-y-3 border-t border-soul-border pt-4">
      <div className="text-xs text-soul-muted">
        {t('auth.signedInAs')}
        <div className="mt-0.5 truncate text-sm text-soul-text" dir="ltr">
          {session.email}
        </div>
        <div className="mt-1 text-soul-gold">{session.role}</div>
      </div>
      <div className="flex flex-wrap gap-2">
        <LanguageSwitch current={locale} label={t('common.language')} back={back} />
        <form action={logoutAction}>
          <button
            type="submit"
            className="inline-flex items-center gap-2 rounded-lg border border-soul-border px-3 py-2 text-sm text-soul-muted transition hover:border-soul-error/50 hover:text-soul-error"
          >
            <LogOut size={16} aria-hidden className="rtl:-scale-x-100" />
            {t('auth.logout')}
          </button>
        </form>
      </div>
    </div>
  );

  return (
    <div className="lg:flex">
      <Sidebar
        items={items}
        tagline={t('app.tagline')}
        consoleLabel={t('app.console')}
        openLabel={t('nav.openMenu')}
        closeLabel={t('nav.closeMenu')}
        footer={footer}
      />
      <main className="min-w-0 flex-1 px-4 py-6 sm:px-6 lg:px-10 lg:py-10">{children}</main>
    </div>
  );
}
