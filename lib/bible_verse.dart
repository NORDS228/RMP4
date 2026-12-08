class BibleVerse {
  const BibleVerse({
    required this.reference,
    required this.text,
    required this.bookCode,
    this.score,
  });

  final String reference;
  final String text;
  final String bookCode;
  final double? score;

  factory BibleVerse.fromSearchJson(Map<String, dynamic> json) {
    final score = json['score'];
    return BibleVerse(
      reference: json['reference']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      bookCode: json['book_code']?.toString() ?? '',
      score: score is num ? score.toDouble() : null,
    );
  }

  factory BibleVerse.fromPassageJson(Map<String, dynamic> json) {
    return BibleVerse(
      reference: json['reference']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      bookCode: json['book_code']?.toString() ?? '',
    );
  }
}

class BiblePassage {
  const BiblePassage({
    required this.reference,
    required this.translationId,
    required this.translationName,
    required this.language,
    required this.text,
  });

  final String reference;
  final String translationId;
  final String translationName;
  final String language;
  final String text;

  factory BiblePassage.fromJson(Map<String, dynamic> json) {
    final translation = json['translation'] is Map<String, dynamic>
        ? json['translation'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return BiblePassage(
      reference: json['reference']?.toString() ?? '',
      translationId: translation['id']?.toString() ?? '',
      translationName: translation['name']?.toString() ?? 'Перевод',
      language: translation['language']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
    );
  }
}
