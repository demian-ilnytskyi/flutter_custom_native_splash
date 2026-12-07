import 'dart:ui';

class DiscoverPerson {
  const DiscoverPerson({
    required this.id,
    required this.name,
    required this.coursesCount,
    required this.followersCount,
    required this.avatarColor,
    required this.isFollowing,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final int coursesCount;
  final int followersCount;
  final Color avatarColor;
  final bool isFollowing;
  final String imageUrl;
}
