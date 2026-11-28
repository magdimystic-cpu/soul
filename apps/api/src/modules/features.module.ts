import { Module } from '@nestjs/common';
import { AdminModule } from './admin/admin.module';
import { AuthenticationModule } from './authentication/authentication.module';
import { EventsModule } from './events/events.module';
import { FriendsModule } from './friends/friends.module';
import { GiftsModule } from './gifts/gifts.module';
import { MessagingModule } from './messaging/messaging.module';
import { ModerationModule } from './moderation/moderation.module';
import { NotificationsModule } from './notifications/notifications.module';
import { PostsModule } from './posts/posts.module';
import { ProfilesModule } from './profiles/profiles.module';
import { RoomsModule } from './rooms/rooms.module';
import { UsersModule } from './users/users.module';

/** Business domains. Phase 01 registers the boundaries; logic lands in later phases. */
export const FEATURE_MODULES = [
  AuthenticationModule,
  UsersModule,
  ProfilesModule,
  RoomsModule,
  MessagingModule,
  FriendsModule,
  GiftsModule,
  PostsModule,
  EventsModule,
  NotificationsModule,
  ModerationModule,
  AdminModule,
];

@Module({ imports: FEATURE_MODULES })
export class FeaturesModule {}
