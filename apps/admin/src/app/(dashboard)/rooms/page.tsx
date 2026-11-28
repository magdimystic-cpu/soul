import { Badge, DataTable, DemoNotice, PageHeader } from '@/components/ui/primitives';
import { requirePermission } from '@/lib/auth/server';
import { demoRooms, type DemoRoom } from '@/lib/demo-data';
import { getI18n } from '@/lib/i18n/server';

export const metadata = { title: 'Rooms' };

const statusTone = {
  LIVE: 'success',
  SCHEDULED: 'purple',
  ENDED: 'neutral',
  SUSPENDED: 'error',
} as const;

export default async function RoomsPage() {
  await requirePermission('rooms:read');
  const { t, formatNumber } = await getI18n();

  return (
    <>
      <PageHeader title={t('rooms.title')} subtitle={t('rooms.subtitle')} />
      <DemoNotice text={t('demo.notice')} badge={t('demo.badge')} />
      <DataTable<DemoRoom>
        rows={demoRooms}
        columns={[
          {
            header: t('rooms.colRoom'),
            cell: (r) => <span className="font-medium">{r.title}</span>,
          },
          {
            header: t('rooms.colHost'),
            cell: (r) => (
              <span className="text-soul-muted" dir="ltr">
                @{r.host}
              </span>
            ),
          },
          {
            header: t('rooms.colListeners'),
            cell: (r) => <span className="tabular-nums">{formatNumber(r.listeners)}</span>,
          },
          {
            header: t('rooms.colStatus'),
            cell: (r) => (
              <Badge tone={statusTone[r.status]}>
                {r.status === 'LIVE' ? (
                  <span className="size-1.5 animate-pulse rounded-full bg-soul-success" />
                ) : null}
                {t(`status.${r.status as 'LIVE' | 'SCHEDULED' | 'ENDED'}`)}
              </Badge>
            ),
          },
        ]}
      />
    </>
  );
}
