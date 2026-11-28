import type { MetadataRoute } from 'next';

/** Makes the admin dashboard installable as a phone/desktop app ("Add to Home screen"). */
export default function manifest(): MetadataRoute.Manifest {
  return {
    id: '/',
    name: 'SOUL Admin',
    short_name: 'SOUL Admin',
    description: 'SOUL — لوحة الإدارة',
    lang: 'ar',
    dir: 'rtl',
    start_url: '/',
    scope: '/',
    display: 'standalone',
    orientation: 'portrait',
    background_color: '#100D20',
    theme_color: '#100D20',
    icons: [
      { src: '/brand/icon-192.png', sizes: '192x192', type: 'image/png' },
      { src: '/brand/icon-512.png', sizes: '512x512', type: 'image/png' },
      {
        src: '/brand/icon-maskable-512.png',
        sizes: '512x512',
        type: 'image/png',
        purpose: 'maskable',
      },
    ],
  };
}
