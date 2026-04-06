class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? profileImage;
  final int playlistsCount;
  final int followersCount;
  final int followingCount;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.profileImage,
    this.playlistsCount = 0,
    this.followersCount = 0,
    this.followingCount = 0,
    this.createdAt,
  });

  String get name => '$firstName $lastName'.trim();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      profileImage: json['avatar_url'] as String?,
      playlistsCount: json['playlists_count'] as int? ?? 0,
      followersCount: json['followers_count'] as int? ?? 0,
      followingCount: json['following_count'] as int? ?? 0,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'avatar_url': profileImage,
      'playlists_count': playlistsCount,
      'followers_count': followersCount,
      'following_count': followingCount,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  // Keeping fromMap/toMap for compatibility if needed, but redirects to fromJson/toJson
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    final updatedMap = Map<String, dynamic>.from(map);
    updatedMap['id'] = id;
    return UserModel.fromJson(updatedMap);
  }

  Map<String, dynamic> toMap() => toJson();

  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? profileImage,
    int? playlistsCount,
    int? followersCount,
    int? followingCount,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      playlistsCount: playlistsCount ?? this.playlistsCount,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

