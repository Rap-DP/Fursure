import 'dart:convert';
import 'dart:io';
//import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class GeminiService {
  static final GeminiService _instance = GeminiService._internal();
  factory GeminiService() => _instance;
  GeminiService._internal();

  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta';
  final String _apiKey = AppStrings.geminiApiKey;

  // ─── Generate AI Haircut Visualization ───────────────────────────────────

  Future<String?> generateHaircutVisualization({
    required String petPhotoBase64,
    required String stylePrompt,
    String? styleName,
  }) async {
    // TODO: Uncomment API call when Gemini API is ready
    // try {
    //   final prompt = styleName != null
    //       ? 'You are a professional pet grooming artist. Apply the "$styleName" grooming style to this pet. $stylePrompt. Generate a realistic visualization showing how this pet would look after the grooming. Keep the pet\'s face and core features recognizable.'
    //       : 'You are a professional pet grooming artist. $stylePrompt. Apply this custom grooming style to this pet in the photo. Generate a realistic visualization.';
    //
    //   final response = await http.post(
    //     Uri.parse(
    //         '$_baseUrl/models/gemini-pro-vision:generateContent?key=$_apiKey'),
    //     headers: {'Content-Type': 'application/json'},
    //     body: json.encode({
    //       'contents': [
    //         {
    //           'parts': [
    //             {
    //               'inlineData': {
    //                 'mimeType': 'image/jpeg',
    //                 'data': petPhotoBase64,
    //               }
    //             },
    //             {'text': prompt},
    //           ]
    //         }
    //       ],
    //       'generationConfig': {
    //         'temperature': 0.7,
    //         'topK': 32,
    //         'topP': 1,
    //         'maxOutputTokens': 2048,
    //       },
    //     }),
    //   );
    //
    //   if (response.statusCode == 200) {
    //     final data = json.decode(response.body);
    //     final candidates = data['candidates'] as List?;
    //     if (candidates != null && candidates.isNotEmpty) {
    //       final parts = candidates[0]['content']['parts'] as List?;
    //       if (parts != null && parts.isNotEmpty) {
    //         for (final part in parts) {
    //           if (part['inlineData'] != null) {
    //             return part['inlineData']['data'] as String?;
    //           }
    //         }
    //       }
    //     }
    //   }
    // } catch (e) {}
    // Return placeholder data
    return 'Placeholder haircut visualization for ${styleName ?? "custom style"}';
  }

  // ─── Generate with Imagen (Gemini Image Generation) ──────────────────────

  Future<String?> generateStyledPetImage({
    required String petPhotoBase64,
    required String styleDescription,
  }) async {
    // TODO: Uncomment API call when Gemini API is ready
    // try {
    //   final response = await http.post(
    //     Uri.parse(
    //         '$_baseUrl/models/gemini-1.5-flash:generateContent?key=$_apiKey'),
    //     headers: {'Content-Type': 'application/json'},
    //     body: json.encode({
    //       'contents': [
    //         {
    //           'parts': [
    //             {
    //               'inlineData': {
    //                 'mimeType': 'image/jpeg',
    //                 'data': petPhotoBase64,
    //               }
    //             },
    //             {
    //               'text':
    //                   'Based on this pet photo, describe in vivid detail how this pet would look after applying the "$styleDescription" grooming style. Be specific about the fur length, shape, styling of different body parts, and overall appearance. Format your response as a detailed visual description that a groomer could follow.'
    //             },
    //           ]
    //         }
    //       ],
    //     }),
    //   );
    //
    //   if (response.statusCode == 200) {
    //     final data = json.decode(response.body);
    //     final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
    //     return text?.toString();
    //   }
    // } catch (e) {}
    // Return placeholder data
    return 'Your pet would look fabulous with the $styleDescription style! This is a styled pet image visualization.';
  }

  // ─── Extract Vaccine Data from Photo ─────────────────────────────────────

  Future<Map<String, dynamic>?> extractVaccineDataFromPhoto(
    String imageBase64,
  ) async {
    // TODO: Uncomment API call when Gemini API is ready
    // try {
    //   final response = await http.post(
    //     Uri.parse(
    //         '$_baseUrl/models/gemini-1.5-flash:generateContent?key=$_apiKey'),
    //     headers: {'Content-Type': 'application/json'},
    //     body: json.encode({
    //       'contents': [
    //         {
    //           'parts': [
    //             {
    //               'inlineData': {
    //                 'mimeType': 'image/jpeg',
    //                 'data': imageBase64,
    //               }
    //             },
    //             {
    //               'text':
    //                   '''Extract vaccination information from this veterinary record image...'''
    //             },
    //           ]
    //         }
    //       ],
    //       'generationConfig': {
    //         'temperature': 0.1,
    //       },
    //     }),
    //   );
    //
    //   if (response.statusCode == 200) {
    //     final data = json.decode(response.body);
    //     final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
    //     if (text != null) {
    //       try {
    //         final cleaned = text
    //             .toString()
    //             .replaceAll('```json', '')
    //             .replaceAll('```', '')
    //             .trim();
    //         return json.decode(cleaned) as Map<String, dynamic>;
    //       } catch (_) {
    //         return {'raw_text': text};
    //       }
    //     }
    //   }
    // } catch (e) {}
    // Return placeholder data
    return {
      'pet_name': 'Sample Pet',
      'vaccines': [
        {
          'name': 'Rabies',
          'date_given': '2024-01-15',
          'next_due': '2025-01-15',
          'vet_clinic': 'Happy Paws Clinic',
          'batch_number': 'RV123456',
        },
        {
          'name': 'DHPP',
          'date_given': '2024-01-15',
          'next_due': '2025-01-15',
          'vet_clinic': 'Happy Paws Clinic',
          'batch_number': 'DH789012',
        },
      ],
      'veterinarian': 'Dr. Smith',
      'notes': 'Placeholder vaccine data',
    };
  }

  // ─── Chat with Gemini ─────────────────────────────────────────────────────

  Future<String?> chat(String message, {String? systemContext}) async {
    // TODO: Uncomment API call when Gemini API is ready
    // try {
    //   final parts = <Map<String, String>>[];
    //   if (systemContext != null) {
    //     parts.add({'text': systemContext});
    //   }
    //   parts.add({'text': message});
    //
    //   final response = await http.post(
    //     Uri.parse(
    //         '$_baseUrl/models/gemini-1.5-flash:generateContent?key=$_apiKey'),
    //     headers: {'Content-Type': 'application/json'},
    //     body: json.encode({
    //       'contents': [
    //         {'parts': parts}
    //       ],
    //     }),
    //   );
    //
    //   if (response.statusCode == 200) {
    //     final data = json.decode(response.body);
    //     return data['candidates']?[0]?['content']?['parts']?[0]?['text']
    //         ?.toString();
    //   }
    // } catch (e) {}
    // Return placeholder data
    return 'This is a placeholder response to your message: "$message". The Gemini API will be integrated soon!';
  }
}
