import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';

/// Service to summarize text using NLP Cloud's BART summarization model.
class NlpService {
  /// Summarize [text] using NLP Cloud API. Returns the summary as a string.
  Future<String> summarize(String text) async {
    if (NLP_API_KEY.isEmpty || NLP_API_KEY == 'YOUR_NLP_CLOUD_API_KEY') {
      throw Exception('NLP API key is not set. Please set NLP_API_KEY in api_constants.dart');
    }

    final uri = Uri.parse(NLP_SUMMARIZE_URL);

    final body = json.encode({
      'text': text,
      // Optional tuning params; NLP Cloud accepts different params — these are common ones.
      'min_length': 5,
      'max_length': 60,
    });

    final response = await http.post(uri, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Token $NLP_API_KEY',
    }, body: body);

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonBody = json.decode(response.body) as Map<String, dynamic>;

      // NLP Cloud's response shape can vary; try multiple common keys.
      // Common candidates: 'summary', 'summary_text', 'generated_text', or a list.
      if (jsonBody.containsKey('summary') && jsonBody['summary'] is String) {
        return jsonBody['summary'] as String;
      }

      if (jsonBody.containsKey('summary_text') && jsonBody['summary_text'] is String) {
        return jsonBody['summary_text'] as String;
      }

      // Sometimes the model returns a list of summaries
      if (jsonBody.containsKey('summary') && jsonBody['summary'] is List) {
        final list = jsonBody['summary'] as List;
        if (list.isNotEmpty) {
          final first = list.first;
          if (first is Map && first.containsKey('summary_text')) {
            return first['summary_text'] as String;
          }
          return first.toString();
        }
      }

      // Fallback: join string values in the body
      final collected = <String>[];
      jsonBody.forEach((k, v) {
        if (v is String) collected.add(v);
      });
      if (collected.isNotEmpty) return collected.join('\n');

      throw Exception('Unexpected NLP API response: ${response.body}');
    } else {
      throw Exception('NLP API error: ${response.statusCode} ${response.reasonPhrase}');
    }
  }
}
