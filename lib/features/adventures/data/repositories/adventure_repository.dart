import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tomoboshi/features/adventures/data/models/adventure_model.dart';

class AdventureRepository {
  static const String _baseUrl = 'https://dummyjson.com/c/eea8-d468-4ba3-ac5f';

  /// Fetches all adventures from the API
  Future<List<AdventureModel>> fetchAdventures() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        if (response.body.trim().isEmpty) {
          throw Exception('Received empty response from server');
        }
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => AdventureModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load adventures: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching adventures: $e');
    }
  }

  /// Fetches adventures filtered by status
  Future<List<AdventureModel>> fetchAdventuresByStatus(String status) async {
    final adventures = await fetchAdventures();
    return adventures
        .where((adventure) => adventure.status.state == status)
        .toList();
  }
}

