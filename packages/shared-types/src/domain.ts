/**
 * Domain enums and public DTO shapes. They mirror `apps/api/prisma/schema.prisma`
 * and are the documented interface between API, admin and mobile.
 */
export const ACCOUNT_STATUSES = ['ACTIVE', 'SUSPENDED', 'BANNED', 'DEACTIVATED'] as const;
export type AccountStatus = (typeof ACCOUNT_STATUSES)[number];

export const AGE_GROUP_CODES = ['TEEN_16_17', 'ADULT_18_PLUS'] as const;
export type AgeGroupCode = (typeof AGE_GROUP_CODES)[number];

export const ROOM_STATUSES = ['SCHEDULED', 'LIVE', 'ENDED', 'SUSPENDED'] as const;
export type RoomStatus = (typeof ROOM_STATUSES)[number];

export const ROOM_VISIBILITIES = ['PUBLIC', 'FRIENDS', 'PRIVATE'] as const;
export type RoomVisibility = (typeof ROOM_VISIBILITIES)[number];

export const ROOM_PARTICIPANT_ROLES = ['HOST', 'CO_HOST', 'SPEAKER', 'LISTENER'] as const;
export type RoomParticipantRole = (typeof ROOM_PARTICIPANT_ROLES)[number];

export const REPORT_STATUSES = ['OPEN', 'IN_REVIEW', 'RESOLVED', 'DISMISSED'] as const;
export type ReportStatus = (typeof REPORT_STATUSES)[number];

export const REPORT_REASONS = [
  'SPAM',
  'HARASSMENT',
  'HATE_SPEECH',
  'SEXUAL_CONTENT',
  'VIOLENCE',
  'MINOR_SAFETY',
  'IMPERSONATION',
  'OTHER',
] as const;
export type ReportReason = (typeof REPORT_REASONS)[number];

export interface UserSummary {
  id: string;
  username: string;
  displayName: string;
  avatarUrl: string | null;
  status: AccountStatus;
  createdAt: string;
}

export interface RoomSummary {
  id: string;
  title: string;
  topic: string | null;
  status: RoomStatus;
  visibility: RoomVisibility;
  hostId: string;
  /** Mic seats on stage (16–20). */
  micSeats: number;
  listenerCount: number;
  speakerCount: number;
  startedAt: string | null;
}

export interface ReportSummary {
  id: string;
  reason: ReportReason;
  status: ReportStatus;
  targetType: 'USER' | 'ROOM' | 'MESSAGE' | 'POST';
  createdAt: string;
}
