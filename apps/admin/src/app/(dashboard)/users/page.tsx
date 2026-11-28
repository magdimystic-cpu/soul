import { Search } from 'lucide-react';
import { Badge, DataTable, DemoNotice, PageHeader } from '@/components/ui/primitives';
import { requirePermission } from '@/lib/auth/server';
import { demoUsers, type DemoUser } from '@/lib/demo-data';
import { getI18n } from '@/lib/i18n/server';

export const metadata = { title: 'Users' };

const statusTone = {
  ACTIVE: 'success',
  SUSPENDED: 'gold',
  BANNED: 'error',
  DEACTIVATED: 'neutral',
} as const;

export default async function UsersPage() {
  await requirePermission('users:read');
  const { t, formatDate } = await getI18n();

  return (
    <>
      <PageHeader
        title={t('users.title')}
        subtitle={t('users.subtitle')}
        actions={
          <label className="relative block w-full sm:w-72">
            <span className="sr-only">{t('users.search')}</span>
            <Search
              size={16}
              className="absolute inset-y-0 start-3 my-auto text-soul-muted"
              aria-hidden
            />
            <input
              type="search"
              placeholder={t('users.search')}
              disabled
              className="w-full rounded-xl border border-soul-border bg-soul-card py-2.5 ps-9 pe-3 text-sm placeholder:text-soul-muted disabled:opacity-60"
            />
          </label>
        }
      />
      <DemoNotice text={t('demo.notice')} badge={t('demo.badge')} />
      <DataTable<DemoUser>
        rows={demoUsers}
        columns={[
          {
            header: t('users.colUser'),
            cell: (u) => (
              <div className="flex items-center gap-3">
                <div className="soul-gradient grid size-9 place-items-center rounded-full text-sm font-bold text-soul-gold">
                  {u.displayName.charAt(0)}
                </div>
                <div>
                  <div className="font-medium">{u.displayName}</div>
                  <div className="text-xs text-soul-muted" dir="ltr">
                    @{u.username}
                  </div>
                </div>
              </div>
            ),
          },
          {
            header: t('users.colStatus'),
            cell: (u) => <Badge tone={statusTone[u.status]}>{t(`status.${u.status}`)}</Badge>,
          },
          {
            header: t('users.colRole'),
            cell: (u) => <span className="text-soul-muted">{u.role}</span>,
          },
          {
            header: t('users.colJoined'),
            cell: (u) => <span className="text-soul-muted">{formatDate(u.createdAt)}</span>,
          },
        ]}
      />
    </>
  );
}
