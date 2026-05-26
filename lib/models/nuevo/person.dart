// Nuevo modelo Person/Actor para la funcionalidad de actores
// Basado en MoviesMinhang - añadido sin modificar el modelo Movie original

import 'dart:convert';

/// Representa un actor/actriz o persona de la base de datos de TMDB.
class Person {
  bool adult;
  int gender;
  int id;
  List<KnownFor> knownFor;
  String knownForDepartment;
  String name;
  double popularity;
  String profilePath;
  String biography;
  String birthday;
  String placeOfBirth;

  Person({
    required this.adult,
    required this.gender,
    required this.id,
    required this.knownFor,
    required this.knownForDepartment,
    required this.name,
    required this.popularity,
    required this.profilePath,
    this.biography = '',
    this.birthday = '',
    this.placeOfBirth = '',
  });

  /// Construye un Person a partir del JSON de la lista popular (/person/popular)
  factory Person.fromMap(Map<String, dynamic> map) {
    return Person(
      adult: map['adult'] ?? false,
      gender: map['gender']?.toInt() ?? 0,
      id: map['id']?.toInt() ?? 0,
      knownFor: List<KnownFor>.from(
        map['known_for']?.map((x) => KnownFor(
              adult: x['adult'] ?? false,
              backdropPath: x['backdrop_path'] ?? '',
              genreIds: List<int>.from(x['genre_ids'] ?? []),
              id: x['id']?.toInt() ?? 0,
              mediaType: x['media_type'] ?? '',
              originalLanguage: x['original_language'] ?? '',
              originalTitle: x['original_title'] ?? x['original_name'] ?? '',
              overview: x['overview'] ?? '',
              posterPath: x['poster_path'] ?? '',
              releaseDate:
                  DateTime.tryParse(x['release_date'] ?? '') ?? DateTime(1900),
              title: x['title'] ?? x['name'] ?? '',
              video: x['video'] ?? false,
              voteAverage: x['vote_average']?.toDouble() ?? 0.0,
              voteCount: x['vote_count']?.toInt() ?? 0,
            )) ??
            [],
      ),
      knownForDepartment: map['known_for_department'] ?? '',
      name: map['name'] ?? '',
      popularity: map['popularity']?.toDouble() ?? 0.0,
      profilePath: map['profile_path'] ?? '',
      biography: map['biography'] ?? '',
      birthday: map['birthday'] ?? '',
      placeOfBirth: map['place_of_birth'] ?? '',
    );
  }

  /// Construye un Person a partir del JSON del endpoint de detalle (/person/{id})
  factory Person.fromDetailsMap(Map<String, dynamic> map) {
    return Person(
      adult: map['adult'] ?? false,
      gender: map['gender']?.toInt() ?? 0,
      id: map['id']?.toInt() ?? 0,
      knownFor: [],
      knownForDepartment: map['known_for_department'] ?? '',
      name: map['name'] ?? '',
      popularity: map['popularity']?.toDouble() ?? 0.0,
      profilePath: map['profile_path'] ?? '',
      biography: map['biography'] ?? '',
      birthday: map['birthday'] ?? '',
      placeOfBirth: map['place_of_birth'] ?? '',
    );
  }

  factory Person.fromJson(String source) =>
      Person.fromMap(json.decode(source));
}

/// Representa una película/serie por la que el actor es conocido.
class KnownFor {
  bool adult;
  String backdropPath;
  List<int> genreIds;
  int id;
  String mediaType;
  String originalLanguage;
  String originalTitle;
  String overview;
  String posterPath;
  DateTime releaseDate;
  String title;
  bool video;
  double voteAverage;
  int voteCount;

  KnownFor({
    required this.adult,
    required this.backdropPath,
    required this.genreIds,
    required this.id,
    required this.mediaType,
    required this.originalLanguage,
    required this.originalTitle,
    required this.overview,
    required this.posterPath,
    required this.releaseDate,
    required this.title,
    required this.video,
    required this.voteAverage,
    required this.voteCount,
  });
}
