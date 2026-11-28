import '../domain/ranked_user.dart';
import '../domain/rooms_repository.dart';
import '../domain/voice_room.dart';

/// DEMO DATA — UI preview only. Not connected to the SOUL API.
class DemoRoomsRepository implements RoomsRepository {
  const DemoRoomsRepository({this.latency = const Duration(milliseconds: 350)});

  final Duration latency;

  static const List<String> _names = [
    'نور', 'سامي', 'ليلى', 'ياسر', 'ريم', 'Omar', 'Huda', 'خالد', 'سارة', 'Adam',
    'منى', 'فهد', 'Lina', 'علي', 'جود', 'Yousef', 'رهف', 'Karim', 'هيا', 'Zaid',
  ];

  static const List<String?> _frames = [
    'frame_lion', null, null, 'frame_legend', null, 'frame_rose', 'frame_dragon', null, 'frame_galaxy', null,
  ];

  /// Fills the first [count] seats; seat 1 is the host. Every 3rd speaker is talking.
  static List<RoomSpeaker> _stage(String roomId, int count, {int offset = 0}) => [
        for (var i = 0; i < count; i++)
          RoomSpeaker(
            id: '$roomId-seat-${i + 1}',
            displayName: _names[(i + offset) % _names.length],
            isHost: i == 0,
            isSpeaking: i % 3 == 0,
            vipLevel: const [7, 0, 2, 5, 0, 1, 6, 0, 3, 0][i % 10],
            frameId: _frames[i % _frames.length],
          ),
      ];

  static final List<VoiceRoom> _rooms = [
    VoiceRoom(
      id: 'demo-room-1',
      displayId: '100245',
      title: 'سهرة شعر وقصص',
      topic: 'نتبادل القصائد والحكايات القصيرة',
      category: RoomCategory.chat,
      listenerCount: 214,
      micSeats: 20,
      speakers: _stage('demo-room-1', 14),
      countryCode: 'YE',
      level: 18,
      familyName: 'عائلة القمر',
    ),
    VoiceRoom(
      id: 'demo-room-2',
      displayId: '200318',
      title: 'Tech Talk Night',
      topic: 'Building apps in 2026',
      category: RoomCategory.learning,
      language: 'en',
      listenerCount: 96,
      speakers: _stage('demo-room-2', 9, offset: 5),
      countryCode: 'AE',
      level: 9,
      theme: 3,
    ),
    VoiceRoom(
      id: 'demo-room-3',
      displayId: '300777',
      title: 'جلسة عود هادئة',
      topic: 'موسيقى حية وطلبات المستمعين',
      category: RoomCategory.music,
      listenerCount: 158,
      speakers: _stage('demo-room-3', 6, offset: 3),
      countryCode: 'SA',
      level: 14,
      theme: 1,
      inPk: true,
    ),
    VoiceRoom(
      id: 'demo-room-4',
      displayId: '400512',
      title: 'تعلّم الإنجليزية معاً',
      topic: 'محادثة للمبتدئين',
      category: RoomCategory.learning,
      listenerCount: 73,
      micSeats: 20,
      speakers: _stage('demo-room-4', 18, offset: 4),
      countryCode: 'EG',
      level: 7,
      theme: 4,
    ),
    VoiceRoom(
      id: 'demo-room-5',
      displayId: '500909',
      title: 'Gaming Lounge',
      topic: 'Weekend squads',
      category: RoomCategory.gaming,
      language: 'en',
      listenerCount: 41,
      speakers: _stage('demo-room-5', 4, offset: 15),
      countryCode: 'MA',
      level: 5,
      theme: 5,
    ),
    VoiceRoom(
      id: 'demo-room-6',
      displayId: '600123',
      title: 'ليالي صنعاء',
      topic: 'سمر وأغاني تراثية',
      category: RoomCategory.music,
      listenerCount: 389,
      micSeats: 20,
      speakers: _stage('demo-room-6', 16, offset: 7),
      countryCode: 'YE',
      level: 26,
      theme: 2,
      inPk: true,
      familyName: 'عائلة الصقور',
    ),
    VoiceRoom(
      id: 'demo-room-7',
      displayId: '700456',
      title: 'تحدي الأصوات',
      topic: 'مين صوته أحلى الليلة؟',
      category: RoomCategory.chat,
      listenerCount: 265,
      speakers: _stage('demo-room-7', 12, offset: 9),
      countryCode: 'IQ',
      level: 21,
      theme: 6,
      inPk: true,
    ),
    VoiceRoom(
      id: 'demo-room-8',
      displayId: '800789',
      title: 'دردشة البنات',
      topic: 'مساحة آمنة وسوالف',
      category: RoomCategory.chat,
      listenerCount: 132,
      speakers: _stage('demo-room-8', 8, offset: 2),
      countryCode: 'JO',
      level: 11,
      theme: 7,
      familyName: 'عائلة الورد',
    ),
    VoiceRoom(
      id: 'demo-room-9',
      displayId: '900321',
      title: 'مسابقة الألغاز',
      topic: 'ألغاز وجوائز رمزية',
      category: RoomCategory.gaming,
      listenerCount: 87,
      speakers: _stage('demo-room-9', 7, offset: 11),
      countryCode: 'KW',
      level: 8,
      theme: 5,
    ),
    VoiceRoom(
      id: 'demo-room-10',
      displayId: '110654',
      title: 'قعدة الأصدقاء',
      topic: 'سوالف خفيفة قبل النوم',
      category: RoomCategory.chat,
      listenerCount: 54,
      speakers: _stage('demo-room-10', 5, offset: 13),
      countryCode: 'OM',
      level: 4,
      theme: 3,
      familyName: 'عائلة القمر',
    ),
    VoiceRoom(
      id: 'demo-room-11',
      displayId: '120987',
      title: 'مقامات وطرب',
      topic: 'سماع كلاسيكي',
      category: RoomCategory.music,
      listenerCount: 176,
      micSeats: 20,
      speakers: _stage('demo-room-11', 10, offset: 6),
      countryCode: 'SY',
      level: 16,
      theme: 1,
      inPk: true,
    ),
    VoiceRoom(
      id: 'demo-room-12',
      displayId: '130246',
      title: 'Morning Coffee',
      topic: 'Chill English chat',
      category: RoomCategory.chat,
      language: 'en',
      listenerCount: 38,
      speakers: _stage('demo-room-12', 3, offset: 17),
      countryCode: 'DZ',
      level: 3,
      theme: 4,
    ),
    VoiceRoom(
      id: 'demo-room-13',
      displayId: '140135',
      title: 'أرز وسهر',
      topic: 'سوالف وموسيقى',
      category: RoomCategory.music,
      listenerCount: 121,
      speakers: _stage('demo-room-13', 8, offset: 1),
      countryCode: 'LB',
      level: 12,
      theme: 2,
    ),
    VoiceRoom(
      id: 'demo-room-14',
      displayId: '150246',
      title: 'زيتون البلاد',
      topic: 'حكايات الجدات',
      category: RoomCategory.chat,
      listenerCount: 143,
      speakers: _stage('demo-room-14', 9, offset: 8),
      countryCode: 'PS',
      level: 15,
      theme: 5,
      inPk: true,
      familyName: 'عائلة الصقور',
    ),
    VoiceRoom(
      id: 'demo-room-15',
      displayId: '160357',
      title: 'نيل وسمر',
      topic: 'أغاني وطرب سوداني',
      category: RoomCategory.music,
      listenerCount: 98,
      speakers: _stage('demo-room-15', 6, offset: 10),
      countryCode: 'SD',
      level: 9,
      theme: 1,
    ),
    VoiceRoom(
      id: 'demo-room-16',
      displayId: '170468',
      title: 'قهوة تونسية',
      topic: 'نقاش خفيف',
      category: RoomCategory.chat,
      listenerCount: 64,
      speakers: _stage('demo-room-16', 5, offset: 12),
      countryCode: 'TN',
      level: 6,
      theme: 6,
    ),
    VoiceRoom(
      id: 'demo-room-17',
      displayId: '180579',
      title: 'ليالي طرابلس',
      topic: 'مسابقات وضحك',
      category: RoomCategory.gaming,
      listenerCount: 72,
      speakers: _stage('demo-room-17', 7, offset: 14),
      countryCode: 'LY',
      level: 7,
      theme: 4,
      inPk: true,
    ),
    VoiceRoom(
      id: 'demo-room-18',
      displayId: '190680',
      title: 'لؤلؤة الخليج',
      topic: 'شعر نبطي',
      category: RoomCategory.chat,
      listenerCount: 188,
      micSeats: 20,
      speakers: _stage('demo-room-18', 13, offset: 3),
      countryCode: 'QA',
      level: 19,
      familyName: 'عائلة الورد',
    ),
    VoiceRoom(
      id: 'demo-room-19',
      displayId: '210791',
      title: 'İstanbul Gece',
      topic: 'Türkçe sohbet',
      category: RoomCategory.chat,
      language: 'tr',
      listenerCount: 57,
      speakers: _stage('demo-room-19', 4, offset: 16),
      countryCode: 'TR',
      level: 5,
      theme: 7,
    ),
    VoiceRoom(
      id: 'demo-room-20',
      displayId: '220802',
      title: 'London Lounge',
      topic: 'Late night talk',
      category: RoomCategory.chat,
      language: 'en',
      listenerCount: 45,
      speakers: _stage('demo-room-20', 3, offset: 18),
      countryCode: 'GB',
      level: 4,
      theme: 3,
    ),
    VoiceRoom(
      id: 'demo-room-21',
      displayId: '230913',
      title: 'بحر البحرين',
      topic: 'ألحان خليجية',
      category: RoomCategory.music,
      listenerCount: 83,
      speakers: _stage('demo-room-21', 6, offset: 19),
      countryCode: 'BH',
      level: 8,
      theme: 2,
    ),
    VoiceRoom(
      id: 'demo-room-22',
      displayId: '240124',
      title: 'صحراء شنقيط',
      topic: 'شعر حساني',
      category: RoomCategory.chat,
      listenerCount: 39,
      speakers: _stage('demo-room-22', 4, offset: 6),
      countryCode: 'MR',
      level: 3,
      theme: 1,
    ),
  ];

  static const List<RankedUser> _wealth = [
    RankedUser(rank: 1, userId: 'demo-user-1', displayName: 'أبو فهد', score: 1840000, vipLevel: 9, frameId: 'frame_legend'),
    RankedUser(rank: 2, userId: 'demo-user-2', displayName: 'ملكة الورد', score: 965000, vipLevel: 7, frameId: 'frame_rose'),
    RankedUser(rank: 3, userId: 'demo-user-3', displayName: 'Zaid', score: 412500, vipLevel: 6, frameId: 'frame_lion'),
    RankedUser(rank: 4, userId: 'demo-user-4', displayName: 'نجم الليل', score: 230000, vipLevel: 5),
    RankedUser(rank: 5, userId: 'demo-user-5', displayName: 'هيا', score: 118000, vipLevel: 3),
  ];

  @override
  bool get isDemo => true;

  @override
  Future<List<VoiceRoom>> fetchLiveRooms({RoomsTab tab = RoomsTab.explore}) async {
    await Future<void>.delayed(latency);
    return switch (tab) {
      RoomsTab.explore => _rooms,
      RoomsTab.hot => [..._rooms]..sort((a, b) => b.audienceCount.compareTo(a.audienceCount)),
      RoomsTab.pk => _rooms.where((r) => r.inPk).toList(),
      RoomsTab.family => _rooms.where((r) => r.familyName != null).toList(),
      RoomsTab.game => _rooms.where((r) => r.category == RoomCategory.gaming).toList(),
    };
  }

  @override
  Future<List<RankedUser>> fetchWealthRanking({int limit = 3}) async {
    await Future<void>.delayed(latency);
    return _wealth.take(limit).toList();
  }

  @override
  Future<VoiceRoom?> fetchRoom(String roomId) async {
    await Future<void>.delayed(latency);
    for (final room in _rooms) {
      if (room.id == roomId) return room;
    }
    return null;
  }
}
