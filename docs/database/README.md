# SOUL — Database architecture (Phase 01)

**Engine:** PostgreSQL 16 · **ORM:** Prisma 7 (`prisma-client` generator + `@prisma/adapter-pg`)
**Source of truth:** [`apps/api/prisma/schema.prisma`](../../apps/api/prisma/schema.prisma)

Phase 01 delivers the _validated_ schema (relations, keys, indexes, privacy notes) and a generated,
type-checked client. The first migration is created on a machine with internet access
(`pnpm db:migrate --name init`) because Prisma's schema engine is a downloaded binary — see the
Phase 01 report. No data (fake or real) is seeded.

## Conventions

| Topic        | Rule                                                                                                                                                                                                       |
| ------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Primary keys | `UUID v7` (`@default(uuid(7))`, time-ordered → B-tree friendly, no enumeration of ids). Join tables use composite PKs.                                                                                     |
| Naming       | snake_case tables/columns in SQL (`@@map`/`@map`), camelCase in code.                                                                                                                                      |
| Timestamps   | `created_at` everywhere, `updated_at` where rows change, `deleted_at` for recoverable user content.                                                                                                        |
| Foreign keys | Every relation declares `onDelete`: `Cascade` for owned data, `SetNull` for history that must survive (messages, reports, gifts, audit), `Restrict` for reference data (roles, age groups, gifts catalog). |
| Enums        | Native PostgreSQL enums, mirrored in `packages/shared-types`.                                                                                                                                              |

## Entity map

```mermaid
erDiagram
  Role ||--o{ User : has
  Role ||--o{ RolePermission : grants
  Permission ||--o{ RolePermission : in
  AgeGroup ||--o{ User : classifies
  User ||--|| Profile : has
  User ||--|| UserSettings : has
  User ||--o{ Room : hosts
  Room ||--o{ RoomParticipant : contains
  User ||--o{ RoomParticipant : joins
  Conversation ||--o{ ConversationParticipant : has
  User ||--o{ ConversationParticipant : member
  Conversation ||--o{ Message : contains
  User ||--o{ Message : sends
  User ||--o{ Friendship : requests
  User ||--o{ UserBlock : blocks
  User ||--o{ Post : writes
  Gift ||--o{ GiftTransaction : sent_as
  User ||--o{ GiftTransaction : sends_receives
  User ||--o{ Event : organizes
  Event ||--o{ EventAttendee : rsvps
  User ||--o{ Notification : receives
  User ||--o{ Report : files
  Report ||--o{ ModerationAction : leads_to
  User ||--o{ AuditLog : acts
```

## Tables, keys and indexes

| Table                       | Primary key                   | Foreign keys (on delete)                                                    | Indexes / unique                                                                                |
| --------------------------- | ----------------------------- | --------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| `users`                     | `id`                          | `role_id`→roles (Restrict), `age_group_id`→age_groups (Restrict)            | unique `email`, `phone`, `username`; idx `status`, `role_id`, `age_group_id`, `created_at`      |
| `profiles`                  | `user_id`                     | `user_id`→users (Cascade)                                                   | idx `display_name`                                                                              |
| `user_settings`             | `user_id`                     | `user_id`→users (Cascade)                                                   | —                                                                                               |
| `age_groups`                | `id`                          | —                                                                           | unique `code`                                                                                   |
| `roles` / `permissions`     | `id`                          | —                                                                           | unique `code`                                                                                   |
| `role_permissions`          | (`role_id`,`permission_id`)   | both Cascade                                                                | idx `permission_id`                                                                             |
| `rooms`                     | `id`                          | `host_id`→users (Cascade), `minimum_age_group_id` (SetNull)                 | idx (`status`,`visibility`), `host_id`, `scheduled_for`                                         |
| `room_participants`         | `id`                          | `room_id`, `user_id` (Cascade)                                              | idx (`room_id`,`left_at`) — live roster; (`user_id`,`joined_at`)                                |
| `conversations`             | `id`                          | —                                                                           | idx `last_message_at` (inbox ordering)                                                          |
| `conversation_participants` | (`conversation_id`,`user_id`) | both Cascade                                                                | idx `user_id`                                                                                   |
| `messages`                  | `id`                          | `conversation_id` (Cascade), `sender_id` (SetNull), `reply_to_id` (SetNull) | idx (`conversation_id`,`created_at` DESC) — pagination; `sender_id`                             |
| `friendships`               | `id`                          | requester/addressee (Cascade)                                               | unique (`requester_id`,`addressee_id`); idx (`addressee_id`,`status`)                           |
| `user_blocks`               | (`blocker_id`,`blocked_id`)   | both Cascade                                                                | idx `blocked_id`                                                                                |
| `posts`                     | `id`                          | `author_id` (Cascade), `room_id` (SetNull)                                  | idx (`author_id`,`created_at` DESC), (`visibility`,`created_at` DESC)                           |
| `gifts`                     | `id`                          | —                                                                           | unique `code`; idx (`is_active`,`sort_order`)                                                   |
| `gift_transactions`         | `id`                          | `gift_id` (Restrict), sender/receiver/room (SetNull)                        | idx (`receiver_id`,`created_at` DESC), (`sender_id`,`created_at` DESC), `room_id`               |
| `events`                    | `id`                          | `organizer_id` (Cascade), `room_id` (SetNull)                               | idx (`status`,`starts_at`), `organizer_id`                                                      |
| `event_attendees`           | (`event_id`,`user_id`)        | both Cascade                                                                | idx `user_id`                                                                                   |
| `notifications`             | `id`                          | `recipient_id` (Cascade)                                                    | idx (`recipient_id`,`read_at`,`created_at` DESC) — unread badge + inbox                         |
| `reports`                   | `id`                          | reporter/targets/assignee (SetNull)                                         | idx (`status`,`created_at`), (`reason`,`status`), `target_user_id`, (`assigned_to_id`,`status`) |
| `moderation_actions`        | `id`                          | actor/target/report (SetNull)                                               | idx (`target_user_id`,`created_at` DESC), (`actor_id`,`created_at` DESC), `report_id`           |
| `audit_logs`                | `id`                          | `actor_id` (SetNull)                                                        | idx (`entity_type`,`entity_id`), (`actor_id`,`created_at` DESC), `created_at`                   |

Constraints added as raw SQL at the end of the first migration (Prisma cannot express them):
`CHECK (requester_id <> addressee_id)` on `friendships`, `CHECK (blocker_id <> blocked_id)` on
`user_blocks`, `CHECK (price_coins > 0)` on `gifts`, `CHECK (quantity > 0)` on `gift_transactions`,
and a partial unique index `room_participants (room_id, user_id) WHERE left_at IS NULL` (one active
session per user per room).

## Privacy considerations

1. **Data minimisation.** Only `email` is mandatory PII. `phone` is optional. `birth_date` exists only
   to derive the age group and is never returned by public endpoints.
2. **Separation of public and private data.** Public profile fields live in `profiles`; contact and
   identity fields stay in `users` and are excluded from public DTOs (see `UserSummary`).
3. **Minors.** The platform minimum is 16. `age_groups` drives safety defaults: teen accounts get
   DMs limited to friends, no adult-only rooms (`rooms.minimum_age_group_id`), and stricter
   discovery. Reports with reason `MINOR_SAFETY` are prioritised.
4. **Private messages.** Message bodies are readable only by participants; moderators access a
   message only through a report that references it, and that access is written to `audit_logs`.
5. **Blocking.** `user_blocks` is enforced in every query path (rooms, search, DMs, notifications).
6. **Reporter anonymity.** `reports.reporter_id` is never exposed to the reported user.
7. **Credentials.** Passwords are stored only as Argon2id hashes (`password_hash`); tokens never
   reach the database in plain text.
8. **Audit trail.** `audit_logs` is append-only (the app DB role gets no `UPDATE`/`DELETE`); IPs are
   stored as salted hashes, not raw.
9. **Right to erasure.** Deleting a user cascades owned data (profile, settings, memberships) and
   anonymises history (`SET NULL` on messages, gifts, reports, audit logs).
10. **Notifications payloads** carry ids for deep links only — never message contents.
