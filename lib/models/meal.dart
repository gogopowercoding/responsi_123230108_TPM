class Meal {
  final String id;
  final String name;
  final String thumb;
  final String area;

  Meal({
    required this.id,
    required this.name,
    required this.thumb,
    required this.area,
  });
  factory Meal.fromFilterJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      thumb: json['strMealThumb'] ?? '',
      area: '',
    );
  }
  factory Meal.fromDetailJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      thumb: json['strMealThumb'] ?? '',
      area: json['strArea'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'thumb': thumb,
        'area': area,
      };

  factory Meal.fromJsonMap(Map<String, dynamic> json) {
    return Meal(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      thumb: json['thumb'] ?? '',
      area: json['area'] ?? '',
    );
  }
}
