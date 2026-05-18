class Article {
  final int idMeal;
  final String title;
  final String category;
  final String youtube;
  final String source;
  final String imageUrl;
  final String area;
  final String country;
  final String intructions;

  Article({
    required this.idMeal,
    required this.title,
    required this.youtube,
    required this.source,
    required this.imageUrl,
    required this.area,
    required this.category,
    required this.country,
    required this.intructions,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      idMeal: int.tryParse(json['idMeal']?.toString() ?? '') ?? 0,
      title: json['strMeal'] ?? '',
      category: json['strCategory'] ?? '',
      youtube: json['strYoutube'] ?? '',
      source: json['strSource'] ?? '',
      imageUrl: json['strMealThumb'] ?? '',
      area: json['strArea'] ?? '',
      country: json['strCountry'] ?? '',
      intructions: json['strInstructions'] ?? '',
    );
  }
}
