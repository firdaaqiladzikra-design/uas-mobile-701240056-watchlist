
class Movie {
  final int? id;
  final String title;
  final String type;
  final String genre;
  final int year;
  final double rating;
  final String status;
  final String note;
  final String? posterPath;
  final String synopsis;

  Movie({
    this.id,
    required this.title,
    required this.type,
    required this.genre,
    required this.year,
    required this.rating,
    required this.status,
    required this.note,
    this.posterPath,
    this.synopsis = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'genre': genre,
      'year': year,
      'rating': rating,
      'status': status,
      'note': note,
      'posterPath': posterPath,
      'synopsis': synopsis,
    };
  }

  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'],
      title: map['title'],
      type: map['type'],
      genre: map['genre'],
      year: map['year'],
      rating: (map['rating'] as num).toDouble(),
      status: map['status'],
      note: map['note'],
      posterPath: map['posterPath'] as String?,
      synopsis: map['synopsis'] as String? ?? '',
    );
  }
}
