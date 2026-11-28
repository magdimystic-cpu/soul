import 'server-only';
import { cookies } from 'next/headers';
import {
  DEFAULT_LOCALE,
  directionFor,
  isSupportedLocale,
  type SupportedLocale,
} from '@soul/shared-config';
import { dictionaries, type DictionaryKey } from './dictionaries';

export const LOCALE_COOKIE = 'soul_locale';

export async function getLocale(): Promise<SupportedLocale> {
  const value = (await cookies()).get(LOCALE_COOKIE)?.value;
  return isSupportedLocale(value) ? value : DEFAULT_LOCALE;
}

export async function getI18n() {
  const locale = await getLocale();
  const dict = dictionaries[locale];
  return {
    locale,
    dir: directionFor(locale),
    t: (key: DictionaryKey) => dict[key],
    formatDate: (iso: string) =>
      new Intl.DateTimeFormat(locale === 'ar' ? 'ar-EG' : 'en-GB', { dateStyle: 'medium' }).format(
        new Date(iso),
      ),
    formatNumber: (n: number) =>
      new Intl.NumberFormat(locale === 'ar' ? 'ar-EG' : 'en-US').format(n),
  };
}
