import { Activity, Database, Server } from 'lucide-react';
import { Badge, Card, DemoNotice, PageHeader, StatCard } from '@/components/ui/primitives';
import { fetchApiHealth } from '@/lib/api-health';
import { requirePermission } from '@/lib/auth/server';
import { demoReports, demoStats, demoWeeklyActivity } from '@/lib/demo-data';
import { getI18n } from '@/lib/i18n/server';

export const metadata = { title: 'Overview' };
export const dynamic = 'force-dynamic';

export default async function OverviewPage() {
  await requirePermission('dashboard:view');
  const { t, formatNumber, formatDate } = await getI18n();
  const health = await fetchApiHealth();
  const max = Math.max(...demoWeeklyActivity.map((d) => d.value));

  const apiTone = !health ? 'error' : health.status === 'ok' ? 'success' : 'gold';
  const apiLabel = !health
    ? t('overview.apiDown')
    : health.status === 'ok'
      ? t('overview.apiOk')
      : t('overview.apiDegraded');

  return (
    <>
      <PageHeader title={t('overview.title')} subtitle={t('overview.subtitle')} />

      {/* Live data — real call to the API health endpoint */}
      <Card className="mb-6">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div className="flex items-center gap-3">
            <Activity className="text-soul-gold" aria-hidden />
            <h2 className="font-semibold">{t('overview.apiStatus')}</h2>
            <Badge tone={apiTone}>{apiLabel}</Badge>
          </div>
          {health ? (
            <div className="flex flex-wrap gap-3 text-sm text-soul-muted">
              <span className="inline-flex items-center gap-1.5">
                <Database size={15} aria-hidden /> {t('overview.database')}:
                <Badge tone={health.checks.database === 'up' ? 'success' : 'error'}>
                  {health.checks.database}
                </Badge>
              </span>
              <span className="inline-flex items-center gap-1.5">
                <Server size={15} aria-hidden /> {t('overview.redis')}:
                <Badge tone={health.checks.redis === 'up' ? 'success' : 'error'}>
                  {health.checks.redis}
                </Badge>
              </span>
              <span dir="ltr">
                {t('overview.version')} {health.version}
              </span>
            </div>
          ) : null}
        </div>
      </Card>

      <DemoNotice text={t('demo.notice')} badge={t('demo.badge')} />

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard label={t('overview.totalUsers')} value={formatNumber(demoStats.totalUsers)} />
        <StatCard
          label={t('overview.liveRooms')}
          value={formatNumber(demoStats.liveRooms)}
          hint={<Badge tone="success">{t('status.LIVE')}</Badge>}
        />
        <StatCard
          label={t('overview.openReports')}
          value={formatNumber(demoStats.openReports)}
          hint={<Badge tone="error">{t('status.OPEN')}</Badge>}
        />
        <StatCard label={t('overview.newToday')} value={formatNumber(demoStats.newToday)} />
      </div>

      <div className="mt-6 grid gap-6 xl:grid-cols-5">
        <Card className="xl:col-span-3">
          <h2 className="mb-6 font-semibold">{t('overview.weeklyActivity')}</h2>
          <ul className="flex h-48 items-end gap-3" aria-label={t('overview.weeklyActivity')}>
            {demoWeeklyActivity.map((d) => (
              <li key={d.day} className="flex h-full flex-1 flex-col items-center gap-2">
                <span className="text-xs tabular-nums text-soul-muted">
                  {formatNumber(d.value)}
                </span>
                <div className="flex w-full flex-1 items-end">
                  <div
                    className="w-full rounded-t-lg bg-gradient-to-t from-soul-purple to-soul-glow"
                    style={{ height: `${(d.value / max) * 100}%` }}
                  />
                </div>
                <span className="text-xs text-soul-muted">{t(`day.${d.day}`)}</span>
              </li>
            ))}
          </ul>
        </Card>

        <Card className="xl:col-span-2">
          <h2 className="mb-4 font-semibold">{t('overview.recentReports')}</h2>
          <ul className="space-y-3">
            {demoReports.slice(0, 3).map((r) => (
              <li
                key={r.id}
                className="flex items-center justify-between gap-3 rounded-xl bg-soul-bg2 px-3 py-2.5"
              >
                <div className="min-w-0">
                  <div className="truncate text-sm font-medium">
                    {t(`reason.${r.reason}` as 'reason.SPAM')}
                  </div>
                  <div className="truncate text-xs text-soul-muted">
                    {r.target} · {formatDate(r.createdAt)}
                  </div>
                </div>
                <Badge tone={r.status === 'OPEN' ? 'error' : 'neutral'}>
                  {t(`status.${r.status}`)}
                </Badge>
              </li>
            ))}
          </ul>
        </Card>
      </div>
    </>
  );
}
