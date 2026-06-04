class Pokemon {
  final int id;
  final String name;
  final String imageUrl;
  final List<String> types;
  final double height;
  final double weight;
  final int baseXp;
  final List<Map<String, dynamic>> stats;

  const Pokemon({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.types,
    required this.height,
    required this.weight,
    required this.baseXp,
    required this.stats,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    return Pokemon(
      id: json['id'] as int,
      name: json['name'] as String,
      imageUrl:
          json['sprites']['other']['official-artwork']['front_default']
              as String,
      types: (json['types'] as List)
          .map((t) => t['type']['name'] as String)
          .toList(),
      height: (json['height'] as int) / 10,
      weight: (json['weight'] as int) / 10,
      baseXp: json['base_experience'] as int? ?? 0,
      stats: (json['stats'] as List)
          .map(
            (s) => {
              'name': s['stat']['name'] as String,
              'value': s['base_stat'] as int,
            },
          )
          .toList(),
    );
  }
}
