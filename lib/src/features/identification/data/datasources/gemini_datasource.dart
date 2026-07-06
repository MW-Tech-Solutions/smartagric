import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class GeminiDatasource {
  Future<Map<String, dynamic>> identifyDiseaseWithGemini(File imageFile, String apiKey) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey',
    );

    final headers = {
      'Content-Type': 'application/json',
    };

    final prompt = "Identify the plant and its disease in this image. "
        "First, determine if the image actually shows a plant leaf or plant part. "
        "If it is not a plant or if no plant is visible, return 'Not a Plant' in the 'disease' field. "
        "If it is a plant, analyze if it is healthy or has a disease. "
        "Provide your output strictly as a JSON object with two fields: "
        "'disease' (string: name of the plant and its disease, 'Healthy', or 'Not a Plant'), and "
        "'treatment' (string: treatment recommendation or care instructions).";

    final body = json.encode({
      'contents': [
        {
          'parts': [
            {'text': prompt},
            {
              'inlineData': {
                'mimeType': 'image/jpeg',
                'data': base64Image,
              }
            }
          ]
        }
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
      }
    });

    try {
      final response = await http.post(url, headers: headers, body: body).timeout(
        const Duration(seconds: 25),
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final textResponse = decoded['candidates'][0]['content']['parts'][0]['text'] as String;
        
        // Clean markdown JSON wrapper if present
        var cleanedText = textResponse.trim();
        if (cleanedText.startsWith('```')) {
          cleanedText = cleanedText.replaceFirst(RegExp(r'^```(json)?'), '');
          cleanedText = cleanedText.replaceFirst(RegExp(r'```$'), '');
          cleanedText = cleanedText.trim();
        }

        final innerJson = json.decode(cleanedText) as Map<String, dynamic>;
        return {
          'label': innerJson['disease'] ?? 'Unknown',
          'treatment': innerJson['treatment'] ?? 'Consult a local agronomist.',
          'confidence': 1.0,
        };
      } else {
        final errorBody = response.body;
        throw Exception('Gemini API error (Status: ${response.statusCode}): $errorBody');
      }
    } catch (e) {
      print('Gemini API Error: $e');
      rethrow;
    }
  }
}
