class Giveaway {
  final int id;
  final String title;
  final String worth;
  final String thumbnail;
  final String image;
  final String description;
  final String instructions;
  final String platforms;
  final String type;
  final String endDate;
  final String status;
  final String giveawayUrl;

  Giveaway({
    required this.id,
    required this.title,
    required this.worth,
    required this.thumbnail,
    required this.image,
    required this.description,
    required this.instructions,
    required this.platforms,
    required this.type,
    required this.endDate,
    required this.status,
    required this.giveawayUrl,
  });

  factory Giveaway.fromJson(Map<String, dynamic> json) {
    return Giveaway(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      worth: json['worth'] ?? 'N/A',
      thumbnail: json['thumbnail'] ?? '',
      image: json['image'] ?? '',
      description: json['description'] ?? '',
      instructions: json['instructions'] ?? '',
      platforms: json['platforms'] ?? '',
      type: json['type'] ?? '',
      endDate: json['end_date'] ?? 'N/A',
      status: json['status'] ?? '',
      giveawayUrl: json['open_giveaway_url'] ?? '',
    );
  }
}