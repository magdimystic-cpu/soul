import Link from 'next/link';
import { ShieldAlert } from 'lucide-react';
import { getI18n } from '@/lib/i18n/server';

export const metadata = { title: 'Forbidden' };

export default async function ForbiddenPage() {
  const { t } = await getI18n();
  return (
    <main className="grid min-h-dvh place-items-center px-4">
      <div className="soul-card max-w-md p-8 text-center">
        <ShieldAlert size={40} className="mx-auto text-soul-error" aria-hidden />
        <h1 className="mt-4 text-xl font-bold">{t('forbidden.title')}</h1>
        <p className="mt-2 text-sm text-soul-muted">{t('forbidden.body')}</p>
        <Link
          href="/"
          className="mt-6 inline-block rounded-xl border border-soul-border px-4 py-2 text-sm hover:border-soul-gold/60"
        >
          {t('forbidden.back')}
        </Link>
      </div>
    </main>
  );
}
