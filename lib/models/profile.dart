class Profile {
  final String name;
  final String? pronouns;
  final String? bio;

  const Profile({required this.name, this.pronouns, this.bio});

  Profile copyWith({String? name, String? pronouns, String? bio}) => Profile(
        name: name ?? this.name,
        pronouns: pronouns ?? this.pronouns,
        bio: bio ?? this.bio,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'pronouns': pronouns,
        'bio': bio,
      };

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        name: (json['name'] as String?)?.trim().isNotEmpty == true ? json['name'] as String : 'You',
        pronouns: json['pronouns'] as String?,
        bio: json['bio'] as String?,
      );
}
