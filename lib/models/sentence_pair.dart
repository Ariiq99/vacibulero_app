/// One example sentence and its Indonesian translation.
class SentencePair {
  final String en;
  final String id;
  const SentencePair(this.en, [this.id = '']);

  Map<String, dynamic> toJson() => {'en': en, 'id': id};

  factory SentencePair.fromJson(Map<String, dynamic> j) =>
      SentencePair((j['en'] ?? '') as String, (j['id'] ?? '') as String);
}
