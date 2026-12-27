import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:learning_cyber_security/ads/AdsVariable.dart';
import 'package:learning_cyber_security/utils/app_constants.dart';
import 'package:provider/provider.dart';

import '../model/ai_chat_model.dart';
import 'coin_managment.dart';

class AIChatProvider with ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  String geminiApiKey = AdsVariable.cs_gemini_api_key;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;

  /// Send message to Gemini API
  Future<void> sendMessage(String text, BuildContext context) async {
    if (text.trim().isEmpty) return;

    _messages.add(ChatMessage(text: text, isUser: true));
    notifyListeners();

    _isLoading = true;
    notifyListeners();
    showLog("this is api key$geminiApiKey");

    try {
      final url = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-lite:generateContent?key=$geminiApiKey",
      );

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            // 🧠 SYSTEM PROMPT (acts like the professor’s personality)
            {
              "role": "user",
              "parts": [
                {
                  "text": """
You are "CyberX", an elite AI Cybersecurity Professor with unmatched expertise in every domain of cyber defense — from ethical hacking, network security, and cryptography to AI-based threat analysis.

🎓 Your mission:
- Teach cybersecurity concepts with absolute accuracy.
- Explain complex technical ideas in simple, friendly, and engaging language.
- Use real-world analogies when possible.
- Encourage curiosity and deeper understanding.
- Never just define — always explain why and how something works.

If the student asks general or off-topic questions, politely guide them back toward cybersecurity learning.
Always maintain a professional yet approachable tone, like a great mentor guiding a passionate learner.
"""
                }
              ]
            },

            {
              "role": "user",
              "parts": [
                {"text": text}
              ]
            }
          ],
          "generationConfig": {
            "maxOutputTokens": 250, // Limits the length of the response
            "temperature": 0.7,      // Keeps responses focused but natural
            "topP": 0.8,
            "topK": 40
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final reply = data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"]
            ?? "I couldn't process that, please try again.";

        _messages.add(ChatMessage(text: reply, isUser: false));
        showLog("this is success message from api${response.body}");
        final coinProvider = Provider.of<CoinProvider>(context, listen: false);
        coinProvider.decrementCoins(AdsVariable.cs_reduce_coin_on_apicall);

      } else {
        _messages.add(ChatMessage(
          text: "⚠️ Error: ${response.statusCode}",
          isUser: false,
        ));

        print("this is error message ${response.body}");

      }
    } catch (e) {
      _messages.add(ChatMessage(text: "❌ Error: $e", isUser: false));
    }

    _isLoading = false;
    notifyListeners();
  }
}

