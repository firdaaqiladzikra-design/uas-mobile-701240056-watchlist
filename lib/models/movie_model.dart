
class Movie {
  final int? id;
  final String title;
  final String type;
  final String genre;
  final int year;
  final double rating;
  final String status;
  final String note;

  Movie({
    this.id,
    required this.title,
    required this.type,
    required this.genre,
    required this.year,
    required this.rating,
    required this.status,
    required this.note,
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
    );
  }
}
