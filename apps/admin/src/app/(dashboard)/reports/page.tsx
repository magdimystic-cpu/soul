import { Badge, DataTable, DemoNotice, PageHeader } from '@/components/ui/primitives';
import { requirePermission } from '@/lib/auth/server';
import { demoReports, type DemoReport } from '@/lib/demo-data';
import { getI18n } from '@/lib/i18n/server';

export const metadata = { title: 'Reports' };

const statusTone = {
  OPEN: 'error',
  IN_REVIEW: 'gold',
  RESOLVED: 'success',
  DISMISSED: 'neutral',
} as const;

export default async function ReportsPage() {
  await requirePermission('reports:read');
  const { t, formatDate } = await getI18n();

  return (
    <>
      <PageHeader title={t('reports.title')} subtitle={t('reports.subtitle')} />
      <DemoNotice text={t('demo.notice')} badge={t('demo.badge')} />
      <DataTable<DemoReport>
        rows={demoReports}
        columns={[
          {
            header: t('reports.colReason'),
            cell: (r) => (
              <span className="font-medium">{t(`reason.${r.reason}` as 'reason.SPAM')}</span>
            ),
          },
          {
            header: t('reports.colTarget'),
            cell: (r) => <span className="text-soul-muted">{r.target}</span>,
          },
          {
            header: t('reports.colStatus'),
            cell: (r) => <Badge tone={statusTone[r.status]}>{t(`status.${r.status}`)}</Badge>,
          },
          {
            header: t('reports.colCreated'),
            cell: (r) => <span className="text-soul-muted">{formatDate(r.createdAt)}</span>,
          },
        ]}
      />
    </>
  );
}
