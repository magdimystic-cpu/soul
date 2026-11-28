/**
 * DEMO DATA — UI preview only.
 * Nothing here comes from the API or the database. Every screen that uses it shows
 * a visible "Demo" notice. Replace with API calls in Phase 02.
 */
import type {
  AccountStatus,
  ReportReason,
  ReportStatus,
  Role,
  RoomStatus,
} from '@soul/shared-types';

export const IS_DEMO_DATA = true;

export const demoStats = { totalUsers: 12840, liveRooms: 37, openReports: 14, newToday: 212 };

export const demoWeeklyActivity: {
  day: 'sat' | 'sun' | 'mon' | 'tue' | 'wed' | 'thu' | 'fri';
  value: number;
}[] = [
  { day: 'sat', value: 62 },
  { day: 'sun', value: 48 },
  { day: 'mon', value: 55 },
  { day: 'tue', value: 71 },
  { day: 'wed', value: 66 },
  { day: 'thu', value: 88 },
  { day: 'fri', value: 95 },
];

export interface DemoUser {
  id: string;
  username: string;
  displayName: string;
  status: AccountStatus;
  role: Role;
  createdAt: string;
}

export const demoUsers: DemoUser[] = [
  {
    id: 'demo-u1',
    username: 'demo_noor',
    displayName: 'نور (تجريبي)',
    status: 'ACTIVE',
    role: 'USER',
    createdAt: '2026-10-02T09:00:00Z',
  },
  {
    id: 'demo-u2',
    username: 'demo_sami',
    displayName: 'Sami (demo)',
    status: 'ACTIVE',
    role: 'MODERATOR',
    createdAt: '2026-09-18T12:30:00Z',
  },
  {
    id: 'demo-u3',
    username: 'demo_layla',
    displayName: 'ليلى (تجريبي)',
    status: 'SUSPENDED',
    role: 'USER',
    createdAt: '2026-08-27T17:10:00Z',
  },
  {
    id: 'demo-u4',
    username: 'demo_omar',
    displayName: 'Omar (demo)',
    status: 'ACTIVE',
    role: 'USER',
    createdAt: '2026-11-20T08:45:00Z',
  },
  {
    id: 'demo-u5',
    username: 'demo_huda',
    displayName: 'هدى (تجريبي)',
    status: 'BANNED',
    role: 'USER',
    createdAt: '2026-07-11T21:05:00Z',
  },
];

export interface DemoRoom {
  id: string;
  title: string;
  host: string;
  listeners: number;
  status: RoomStatus;
}

export const demoRooms: DemoRoom[] = [
  {
    id: 'demo-r1',
    title: 'سهرة شعر وقصص (تجريبي)',
    host: 'demo_noor',
    listeners: 214,
    status: 'LIVE',
  },
  {
    id: 'demo-r2',
    title: 'Tech Talk Night (demo)',
    host: 'demo_omar',
    listeners: 96,
    status: 'LIVE',
  },
  {
    id: 'demo-r3',
    title: 'تعلّم الإنجليزية معاً (تجريبي)',
    host: 'demo_sami',
    listeners: 0,
    status: 'SCHEDULED',
  },
  {
    id: 'demo-r4',
    title: 'Music Lounge (demo)',
    host: 'demo_layla',
    listeners: 0,
    status: 'ENDED',
  },
];

export interface DemoReport {
  id: string;
  reason: ReportReason;
  target: string;
  status: ReportStatus;
  createdAt: string;
}

export const demoReports: DemoReport[] = [
  {
    id: 'demo-p1',
    reason: 'HARASSMENT',
    target: '@demo_huda',
    status: 'OPEN',
    createdAt: '2026-11-27T19:20:00Z',
  },
  {
    id: 'demo-p2',
    reason: 'SPAM',
    target: 'Tech Talk Night (demo)',
    status: 'IN_REVIEW',
    createdAt: '2026-11-27T14:02:00Z',
  },
  {
    id: 'demo-p3',
    reason: 'IMPERSONATION',
    target: '@demo_layla',
    status: 'RESOLVED',
    createdAt: '2026-11-26T10:40:00Z',
  },
  {
    id: 'demo-p4',
    reason: 'OTHER',
    target: '@demo_omar',
    status: 'DISMISSED',
    createdAt: '2026-11-25T08:15:00Z',
  },
];
