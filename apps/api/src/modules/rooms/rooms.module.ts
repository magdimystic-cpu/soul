import { Module } from '@nestjs/common';

/**
 * RoomsModule — live voice rooms: create/schedule/end, discovery, participants,
 * speaker/listener roles, hand raising. Real-time audio transport (WebRTC SFU)
 * and the signaling gateway arrive in a later phase. Owns `rooms`, `room_participants`.
 */
@Module({})
export class RoomsModule {}
