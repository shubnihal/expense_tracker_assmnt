import 'dart:convert';

import 'package:http/http.dart' as http;

class CurrencyServices {
  static Future<Map<String, dynamic>> getExchangeRates() async {
    try {
      final response = await http.get(
        Uri.parse(
          "https://api.exchangerate.host/live?access_key=b5fbb5eccd5a5725347775a0afa901d5&symbols=USD,EUR",
        ),
      );

      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(json.decode(response.body));
      } else {
        throw Exception("Failed to load exchange rates");
      }
    } catch (e) {
      print(e);
      // throw Exception("Failed to load exchange rates: ${e.toString()}");
    }
    return {
      'USD': 1.0,
      'EUR': 0.85,
    }; // Default exchange rates if API call fails
  }
}
