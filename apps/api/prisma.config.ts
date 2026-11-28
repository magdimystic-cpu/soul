import { resolve } from 'node:path';
import { config as loadEnv } from 'dotenv';
import { defineConfig } from 'prisma/config';

// Prisma 7 does not load .env files by itself: load the app-level file first, then the monorepo root.
loadEnv({ path: resolve(__dirname, '.env'), quiet: true });
loadEnv({ path: resolve(__dirname, '../../.env'), quiet: true });

export default defineConfig({
  schema: 'prisma/schema.prisma',
  migrations: {
    path: 'prisma/migrations',
  },
  datasource: {
    // Placeholder keeps `prisma generate`/`validate` working without a database;
    // commands that touch the database require a real DATABASE_URL.
    url:
      process.env.DATABASE_URL ?? 'postgresql://placeholder:placeholder@localhost:5432/placeholder',
  },
});
