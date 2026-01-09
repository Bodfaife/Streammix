class Song {
  final String title;
  final String artist;
  final String cover;
  final String duration;
  final String audioUrl;
  final String genre;

  Song({
    required this.title,
    required this.artist,
    required this.cover,
    required this.duration,
    required this.audioUrl,
    required this.genre,
  });
}

class RedemptionOption {
  final String name;
  final int costPoints;
  final double costCash;
  final String operator;

  RedemptionOption({
    required this.name,
    required this.costPoints,
    required this.costCash,
    required this.operator,
  });
}

class RewardsData {
  int points;
  double cash;
  String conversionRate;
  List<RedemptionOption> redemptionOptions;
  List<Map<String, String>> pointsHistory;

  RewardsData({
    required this.points,
    required this.cash,
    required this.conversionRate,
    required this.redemptionOptions,
    required this.pointsHistory,
  });
}

class MockData {
  static final songs = <Song>[
    Song(
      title: 'Lost in the Night',
      artist: 'Nova Beats',
      cover: 'https://placehold.co/200x200/6C63FF/ffffff?text=Lost',
      duration: '3:42',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      genre: 'Electronic',
    ),
    Song(
      title: 'Electric Dreams',
      artist: 'Astra Tone',
      cover: 'https://placehold.co/200x200/FF33A1/ffffff?text=Electric',
      duration: '4:12',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
      genre: 'Pop',
    ),
    Song(
      title: 'Skyline Flow',
      artist: 'DJ Orion',
      cover: 'https://placehold.co/200x200/10B981/ffffff?text=Skyline',
      duration: '2:59',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
      genre: 'Hip-Hop',
    ),
    Song(
      title: 'Urban Rhythms',
      artist: 'City Grooves',
      cover: 'https://placehold.co/200x200/282645/ffffff?text=Urban',
      duration: '3:15',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
      genre: 'Rap',
    ),
  ];

  static final rewards = RewardsData(
    points: 12450,
    cash: 12.45,
    conversionRate: '1,000 Pts = \$1.00 Cash',
    redemptionOptions: [
      RedemptionOption(
        name: '500MB Data',
        costPoints: 5000,
        costCash: 5.0,
        operator: 'MTN/Glo/Airtel',
      ),
      RedemptionOption(
        name: '\$10 Airtime',
        costPoints: 10000,
        costCash: 10.0,
        operator: 'Any Network',
      ),
      RedemptionOption(
        name: '2GB Data Bundle',
        costPoints: 20000,
        costCash: 20.0,
        operator: 'MTN Only',
      ),
    ],
    pointsHistory: [
      {'source': 'Stream: New Pop Hits', 'points': '+120', 'time': '1 hr ago'},
      {'source': 'Daily Login Bonus', 'points': '+50', 'time': '3 hr ago'},
      {'source': 'Stream: Workout Mix', 'points': '+240', 'time': '1 day ago'},
    ],
  );
}
