import { Languages } from 'lucide-react';
import { setLocaleAction } from '@/app/actions';

export function LanguageSwitch({
  current,
  label,
  back,
}: {
  current: 'ar' | 'en';
  label: string;
  back: string;
}) {
  return (
    <form action={setLocaleAction}>
      <input type="hidden" name="locale" value={current === 'ar' ? 'en' : 'ar'} />
      <input type="hidden" name="back" value={back} />
      <button
        type="submit"
        className="inline-flex items-center gap-2 rounded-lg border border-soul-border px-3 py-2 text-sm text-soul-muted transition hover:border-soul-gold/50 hover:text-soul-text"
      >
        <Languages size={16} aria-hidden />
        {label}
      </button>
    </form>
  );
}
