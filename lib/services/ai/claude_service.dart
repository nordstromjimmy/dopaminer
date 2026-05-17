import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class DpResult {
  final int dpEarned;
  final String aiResponse;

  DpResult({required this.dpEarned, required this.aiResponse});
}

class ClaudeService {
  static const String _baseUrl = 'https://api.anthropic.com/v1/messages';
  static const String _model = 'claude-sonnet-4-20250514';

  String get _apiKey => dotenv.env['CLAUDE_API_KEY'] ?? '';

  Future<DpResult> calculateDp({
    required String activity,
    required int feelingScore,
  }) async {
    final prompt =
        '''
You are the reward engine for Dopaminer, an app that awards Dopamine Points (DP) for real-life activities.

The user has logged the following activity:
- Activity: "$activity"
- Feeling score: $feelingScore out of 10 (how good it felt to them)

Your job is to award between 50 and 500 DP based on two factors:
1. Effort and type of activity — more demanding physical, mental, or creative activities earn more DP
2. Feeling score — a higher feeling score should boost the DP award slightly

Also write a single short, motivating sentence (max 20 words) reacting to the activity. Be specific to what they did, energetic but not over the top.

Respond ONLY with a valid JSON object in this exact format, no preamble, no markdown:
{"dpEarned": 320, "aiResponse": "Your one-liner here."}
''';

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': _apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: jsonEncode({
        'model': _model,
        'max_tokens': 100,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Claude API error: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    final text = decoded['content'][0]['text'] as String;
    final json = jsonDecode(text);

    return DpResult(
      dpEarned: (json['dpEarned'] as int).clamp(50, 500),
      aiResponse: json['aiResponse'] as String,
    );
  }
}
