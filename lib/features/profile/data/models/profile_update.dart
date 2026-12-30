import 'package:equatable/equatable.dart';

/// The changed fields of a `PUT /users` request.
///
/// Null fields are left as they are. An empty [bio] or [country] clears it.
/// [name] can't be cleared, so it must not be empty when it is sent.
class ProfileUpdate extends Equatable {
  const ProfileUpdate({this.name, this.bio, this.country});

  /// Server limits for each field.
  static const maxNameLength = 30;
  static const maxBioLength = 400;
  static const maxCountryLength = 40;

  final String? name;
  final String? bio;
  final String? country;

  bool get isEmpty => name == null && bio == null && country == null;

  /// An error message, or null when the server will accept the values.
  String? validate() {
    final name = this.name;
    if (name != null) {
      if (name.trim().isEmpty) return "Name can't be empty";
      if (name.length > maxNameLength) {
        return 'Use $maxNameLength characters or fewer for your name';
      }
    }
    if ((bio?.length ?? 0) > maxBioLength) {
      return 'Use $maxBioLength characters or fewer for your bio';
    }
    if ((country?.length ?? 0) > maxCountryLength) {
      return 'Use $maxCountryLength characters or fewer for your country';
    }
    return null;
  }

  Map<String, String> toJson() => {
    'name': ?name,
    'bio': ?bio,
    'country': ?country,
  };

  @override
  List<Object?> get props => [name, bio, country];
}
