import { Module } from '@nestjs/common';

/**
 * ModerationModule — user reports, moderation queue, actions (warn, mute, suspend,
 * ban, remove content, end room) with full audit trail. Owns `reports`,
 * `moderation_actions`.
 */
@Module({})
export class ModerationModule {}
