import { SoulMark } from '@/components/brand/soul-logo';
import { LanguageSwitch } from '@/components/layout/language-switch';
import { getI18n } from '@/lib/i18n/server';
import { LoginForm } from './login-form';

export const metadata = { title: 'Sign in' };

export default async function LoginPage({
  searchParams,
}: {
  searchParams: Promise<{ next?: string }>;
}) {
  const { t, locale } = await getI18n();
  const { next } = await searchParams;

  return (
    <main className="grid min-h-dvh place-items-center px-4 py-10">
      <div className="w-full max-w-md">
        <div className="mb-8 flex flex-col items-center text-center">
          <SoulMark size={72} />
          <div className="soul-gold-text mt-4 text-3xl font-bold tracking-[0.35em]" dir="ltr">
            SOUL
          </div>
          <p className="mt-1 text-sm text-soul-muted">{t('app.tagline')}</p>
        </div>

        <div className="soul-card p-6 sm:p-8">
          <h1 className="text-xl font-bold">{t('auth.title')}</h1>
          <p className="mt-1 text-sm text-soul-muted">{t('auth.subtitle')}</p>
          <LoginForm
            next={next ?? '/'}
            labels={{
              email: t('auth.email'),
              password: t('auth.password'),
              submit: t('auth.submit'),
              submitting: t('auth.submitting'),
              invalid: t('auth.invalid'),
              notConfigured: t('auth.notConfigured'),
              rateLimited:
                locale === 'ar'
                  ? 'محاولات كثيرة. حاول مرة أخرى بعد 15 دقيقة.'
                  : 'Too many attempts. Try again in 15 minutes.',
            }}
          />
        </div>

        <div className="mt-6 flex justify-center">
          <LanguageSwitch current={locale} label={t('common.language')} back="/login" />
        </div>
      </div>
    </main>
  );
}
