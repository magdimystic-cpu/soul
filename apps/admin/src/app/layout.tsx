import type { Metadata, Viewport } from 'next';
import '@fontsource-variable/cairo';
import '@fontsource-variable/inter';
import '@/styles/globals.css';
import { getI18n } from '@/lib/i18n/server';

export const metadata: Metadata = {
  title: { default: 'SOUL Admin', template: '%s · SOUL Admin' },
  description: 'SOUL — Your Voice. Your World. Administration console.',
  robots: { index: false, follow: false },
  icons: { icon: '/brand/soul-icon.svg', apple: '/brand/apple-touch-icon.png' },
  appleWebApp: { capable: true, title: 'SOUL Admin', statusBarStyle: 'black-translucent' },
};

export const viewport: Viewport = { themeColor: '#100D20', colorScheme: 'dark' };

export default async function RootLayout({ children }: { children: React.ReactNode }) {
  const { locale, dir } = await getI18n();
  return (
    <html lang={locale} dir={dir} data-theme="dark">
      <body className="text-soul-text">{children}</body>
    </html>
  );
}
