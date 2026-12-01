import 'package:flutter/material.dart';

String? tmdbImage(String? path, {String size = 'w500'}) =>
    (path == null || path.isEmpty)
        ? null
        : 'https://image.tmdb.org/t/p/$size$path';

/// Statuts d'un film/série dans la liste de l'utilisateur.
/// Les valeurs correspondent au filtre du volet SOA : ?statut=avoir|encours|vu
class Status {
  static const avoir = 'avoir';
  static const encours = 'encours';
  static const vu = 'vu';
  static const all = [avoir, encours, vu];

  static String label(String s) {
    switch (s) {
      case avoir:
        return 'À voir';
      case encours:
        return 'En cours';
      default:
        return 'Vu';
    }
  }

  static IconData icon(String s) {
    switch (s) {
      case avoir:
        return Icons.bookmark_added_outlined;
      case encours:
        return Icons.play_circle_outline;
      default:
        return Icons.check_circle_outline;
    }
  }

  static Color color(String s) {
    switch (s) {
      case avoir:
        return Colors.blueAccent;
      case encours:
        return Colors.orangeAccent;
      default:
        return Colors.greenAccent.shade400;
    }
  }
}

class Media {
  final int id;
  final String type; // 'movie' ou 'tv'
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final String year;

  const Media({
    required this.id,
    required this.type,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    this.voteAverage = 0,
    this.year = '',
  });

  String get typeLabel => type == 'tv' ? 'Série' : 'Film';

  static Media? tryParse(Map<String, dynamic> j, {String? defaultType}) {
    final type = (j['media_type'] ?? defaultType ?? 'movie') as String;
    if (type != 'movie' && type != 'tv') return null;
    final id = j['id'];
    if (id is! int) return null;
    final title = (j['title'] ?? j['name'] ?? '') as String;
    final date = (j['release_date'] ?? j['first_air_date'] ?? '') as String;
    return Media(
      id: id,
      type: type,
      title: title.isEmpty ? 'Sans titre' : title,
      overview: (j['overview'] ?? '') as String,
      posterPath: j['poster_path'] as String?,
      backdropPath: j['backdrop_path'] as String?,
      voteAverage: ((j['vote_average'] ?? 0) as num).toDouble(),
      year: date.length >= 4 ? date.substring(0, 4) : '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'overview': overview,
        'posterPath': posterPath,
        'backdropPath': backdropPath,
        'voteAverage': voteAverage,
        'year': year,
      };

  factory Media.fromJson(Map<String, dynamic> j) => Media(
        id: j['id'] as int,
        type: j['type'] as String,
        title: j['title'] as String,
        overview: (j['overview'] ?? '') as String,
        posterPath: j['posterPath'] as String?,
        backdropPath: j['backdropPath'] as String?,
        voteAverage: ((j['voteAverage'] ?? 0) as num).toDouble(),
        year: (j['year'] ?? '') as String,
      );
}

/// Film/série enregistré dans la liste de l'utilisateur.
class SavedMedia {
  final Media media;
  String status;
  int rating; // note personnelle de 0 (aucune) à 5
  String review;
  final DateTime addedAt;

  SavedMedia({
    required this.media,
    required this.status,
    this.rating = 0,
    this.review = '',
    required this.addedAt,
  });

  String get key => '${media.type}-${media.id}';

  Map<String, dynamic> toJson() => {
        'media': media.toJson(),
        'status': status,
        'rating': rating,
        'review': review,
        'addedAt': addedAt.toIso8601String(),
      };

  factory SavedMedia.fromJson(Map<String, dynamic> j) => SavedMedia(
        media: Media.fromJson(Map<String, dynamic>.from(j['media'])),
        status: j['status'] as String,
        rating: (j['rating'] ?? 0) as int,
        review: (j['review'] ?? '') as String,
        addedAt: DateTime.parse(j['addedAt'] as String),
      );
}

class MediaDetails {
  final List<String> genres;
  final String? duration;
  const MediaDetails({this.genres = const [], this.duration});
}
