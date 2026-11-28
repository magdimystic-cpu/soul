import type { ReactNode } from 'react';

type Tone = 'neutral' | 'success' | 'error' | 'gold' | 'purple';

const toneClass: Record<Tone, string> = {
  neutral: 'bg-soul-bg2 text-soul-muted border-soul-border',
  success: 'bg-soul-success/10 text-soul-success border-soul-success/30',
  error: 'bg-soul-error/10 text-soul-error border-soul-error/30',
  gold: 'bg-soul-gold/10 text-soul-gold border-soul-gold/30',
  purple: 'bg-soul-glow/15 text-soul-text border-soul-glow/40',
};

export function Badge({ tone = 'neutral', children }: { tone?: Tone; children: ReactNode }) {
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full border px-2.5 py-0.5 text-xs font-semibold ${toneClass[tone]}`}
    >
      {children}
    </span>
  );
}

export function Card({ children, className = '' }: { children: ReactNode; className?: string }) {
  return <section className={`soul-card p-5 ${className}`}>{children}</section>;
}

export function PageHeader({
  title,
  subtitle,
  actions,
}: {
  title: string;
  subtitle?: string;
  actions?: ReactNode;
}) {
  return (
    <header className="mb-6 flex flex-wrap items-end justify-between gap-4">
      <div>
        <h1 className="text-2xl font-bold">{title}</h1>
        {subtitle ? <p className="mt-1 text-sm text-soul-muted">{subtitle}</p> : null}
      </div>
      {actions}
    </header>
  );
}

export function DemoNotice({ text, badge }: { text: string; badge: string }) {
  return (
    <div
      role="note"
      className="mb-6 flex items-center gap-3 rounded-xl border border-soul-gold/30 bg-soul-gold/5 px-4 py-3 text-sm text-soul-gold"
    >
      <Badge tone="gold">{badge}</Badge>
      <span>{text}</span>
    </div>
  );
}

export function StatCard({
  label,
  value,
  hint,
}: {
  label: string;
  value: string;
  hint?: ReactNode;
}) {
  return (
    <Card>
      <div className="text-sm text-soul-muted">{label}</div>
      <div className="mt-2 text-3xl font-bold tabular-nums">{value}</div>
      {hint ? <div className="mt-2">{hint}</div> : null}
    </Card>
  );
}

export interface Column<T> {
  header: string;
  cell: (row: T) => ReactNode;
  className?: string;
}

export function DataTable<T extends { id: string }>({
  columns,
  rows,
}: {
  columns: Column<T>[];
  rows: T[];
}) {
  return (
    <div className="soul-card overflow-x-auto">
      <table className="w-full min-w-[560px] text-sm">
        <thead>
          <tr className="border-b border-soul-border text-soul-muted">
            {columns.map((c) => (
              <th
                key={c.header}
                scope="col"
                className={`px-4 py-3 text-start font-semibold ${c.className ?? ''}`}
              >
                {c.header}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((row) => (
            <tr
              key={row.id}
              className="border-b border-soul-border/50 last:border-0 hover:bg-soul-bg2/60"
            >
              {columns.map((c) => (
                <td key={c.header} className={`px-4 py-3 ${c.className ?? ''}`}>
                  {c.cell(row)}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
