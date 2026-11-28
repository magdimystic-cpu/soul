import { headers } from 'next/headers';
import { ROLE_PERMISSIONS, hasPermission } from '@soul/shared-types';
import { LanguageSwitch } from '@/components/layout/language-switch';
import { Badge, Card, PageHeader } from '@/components/ui/primitives';
import { requirePermission } from '@/lib/auth/server';
import { getI18n } from '@/lib/i18n/server';

export const metadata = { title: 'Settings' };

export default async function SettingsPage() {
  const session = await requirePermission('settings:read');
  const { t, locale } = await getI18n();
  const back = (await headers()).get('x-soul-pathname') ?? '/settings';
  const canUpdate = hasPermission(session.role, 'settings:update');

  return (
    <>
      <PageHeader title={t('settings.title')} subtitle={t('settings.subtitle')} />
      {!canUpdate ? (
        <p className="mb-6 rounded-xl border border-soul-border bg-soul-bg2 px-4 py-3 text-sm text-soul-muted">
          {t('settings.readOnly')}
        </p>
      ) : null}

      <div className="grid gap-6 lg:grid-cols-2">
        <Card>
          <h2 className="mb-4 font-semibold">{t('settings.account')}</h2>
          <dl className="space-y-3 text-sm">
            <div className="flex justify-between gap-4">
              <dt className="text-soul-muted">{t('auth.email')}</dt>
              <dd dir="ltr">{session.email}</dd>
            </div>
            <div className="flex justify-between gap-4">
              <dt className="text-soul-muted">{t('settings.role')}</dt>
              <dd>
                <Badge tone="gold">{session.role}</Badge>
              </dd>
            </div>
          </dl>
          <h3 className="mb-2 mt-6 text-sm font-semibold text-soul-muted">
            {t('settings.permissions')}
          </h3>
          <ul className="flex flex-wrap gap-2" dir="ltr">
            {ROLE_PERMISSIONS[session.role].map((p) => (
              <li key={p}>
                <Badge tone="purple">{p}</Badge>
              </li>
            ))}
          </ul>
        </Card>

        <Card>
          <h2 className="mb-4 font-semibold">{t('settings.language')}</h2>
          <LanguageSwitch current={locale} label={t('common.language')} back={back} />
          <h2 className="mb-3 mt-8 font-semibold">{t('settings.theme')}</h2>
          <div className="flex flex-wrap gap-2">
            <Badge tone="gold">{t('settings.themeDark')}</Badge>
            <Badge>{t('settings.themeLightSoon')}</Badge>
          </div>
        </Card>
      </div>
    </>
  );
}
