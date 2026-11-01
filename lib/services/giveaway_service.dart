import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/giveaway.dart';

class GiveawayService {
  static const String apiUrl =
      'https://www.gamerpower.com/api/giveaways';

  Future<List<Giveaway>> fetchGiveaways() async {
    final response = await http.get(
      Uri.parse(apiUrl),
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((json) => Giveaway.fromJson(json))
          .toList();
    }

    throw Exception(
      'Failed to load giveaways: ${response.statusCode}',
    );
  }
}