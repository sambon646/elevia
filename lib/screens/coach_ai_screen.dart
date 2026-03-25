import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/bottom_navigation_bar.dart';

class Message {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<Map<String, String>>? programs; // optional program suggestions

  Message({required this.text, required this.isUser, required this.timestamp, this.programs});
}

class CoachAIScreen extends StatefulWidget {
  const CoachAIScreen({super.key});

  @override
  State<CoachAIScreen> createState() => _CoachAIScreenState();
}

class _CoachAIScreenState extends State<CoachAIScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Message> _messages = [
    Message(
      text: 'Bonjour! Je suis votre coach AI. Comment puis-je vous aider aujourd\'hui?',
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ];
  final Map<String, List<String>> _coachAdvice = {
    'relaxation': [
      '🧘 Exercice 1: Respiration 4-7-8',
      'Inspirez pendant 4 secondes, retenez 7 secondes, expirez 8 secondes.',
      '',
      '🌿 Exercice 2: Détente musculaire progressive',
      'Contractez puis relâchez chaque groupe de muscles pendant 5-10 secondes.',
      '',
      '💆 Conseil: Pratiquez 10 minutes par jour pour des résultats optimaux.',
    ],
    'concentration': [
      '🎯 Exercice 1: Focus sur un point',
      'Fixez un point pendant 5 minutes sans distractions.',
      '',
      '🧠 Exercice 2: Méditation de pleine conscience',
      'Concentrez-vous uniquement sur votre respiration pendant 10 minutes.',
      '',
      '⏱️ Conseil: Pratiquez le matin pour une meilleure concentration toute la journée.',
    ],
    'sommeil': [
      '😴 Exercice 1: Relaxation avant le coucher',
      'Écoutez une méditation guidée 15 minutes avant de dormir.',
      '',
      '🌙 Exercice 2: Technique 10-3-2-1-0',
      '10h avant: pas de caféine, 3h avant: no food, 2h avant: pas d\'écran...',
      '',
      '💤 Conseil: Maintenez un horaire de sommeil régulier.',
    ],
    'stress': [
      '😌 Exercice 1: Grounding technique 5-4-3-2-1',
      'Identifiez 5 choses que vous voyez, 4 que vous touchez, etc.',
      '',
      '🧩 Exercice 2: Box breathing',
      'Inspirez-retenez-expirez-patientez pour 4 secondes chacun.',
      '',
      '✨ Conseil: Pratiquez lorsque le stress commence à augmenter.',
    ],
    'confiance': [
      '💪 Exercice 1: Auto-affirmations positives',
      'Répétez: "Je suis capable, je suis fort(e)".',
      '',
      '🌟 Exercice 2: Visualisation positive',
      'Imaginez-vous réussissant votre objectif en détail.',
      '',
      '🎯 Conseil: Pratiquez 5 minutes chaque matin.',
    ],
    'fitness': [
      '🏃 Exercice 1: Marche rapide ou jogging léger',
      'Commencez par 20 minutes, 3 fois par semaine et augmentez progressivement.',
      '',
      '💪 Exercice 2: Circuit d\'entraînement',
      'Alternez squats, pompes et planches pendant 15-20 minutes.',
      '',
      '⚖️ Conseil: Combinez entraînement et alimentation équilibrée pour de meilleurs résultats.',
    ],
    'leadership': [
      '🗣️ Exercice 1: Feedback constructif',
      'Pratiquez donner du feedback clair et spécifique une fois par semaine.',
      '',
      '🤝 Exercice 2: Coaching rapide',
      'Demandez à un collègue ce dont il/elle a besoin et proposez deux actions concrètes.',
      '',
      '📈 Conseil: Travaillez l\'écoute active pour inspirer et mobiliser les autres.',
    ],
  };

  // Sample paid program recommendations per intent
  final Map<String, List<Map<String, String>>> _programRecommendations = {
    'relaxation': [
      {
        'title': 'Healing Burnout',
        'author': 'Dr. Romie Mushtaq',
        'meta': '8 Lessons',
      },
      {
        'title': 'Life Visioning Mastery',
        'author': 'Mindrise Team',
        'meta': 'Summary • 5m',
      },
    ],
    'concentration': [
      {
        'title': 'Focus & Flow',
        'author': 'Dina Proctor',
        'meta': '6 Lessons',
      },
    ],
    'sommeil': [
      {
        'title': 'Deep Sleep Journey',
        'author': 'Dr. Marcus',
        'meta': '7 Lessons',
      },
    ],
    'stress': [
      {
        'title': 'Stress Reset',
        'author': 'Coach S',
        'meta': '4 Lessons',
      },
    ],
    'confiance': [
      {
        'title': 'Confidence Builder',
        'author': 'Emma Lee',
        'meta': '5 Lessons',
      },
    ],
    'fitness': [
      {
        'title': 'Fit & Strong',
        'author': 'Coach Alex',
        'meta': '10 Lessons',
      },
    ],
    'leadership': [
      {
        'title': 'Leadership Essentials',
        'author': 'Team Mindrise',
        'meta': '8 Lessons',
      },
    ],
  };

  // Starter prompts shown at the top of the chat screen
  final List<String> _starterPrompts = [
    'I\'m feeling stressed, tired, or seeking better sleep',
    'I\'m looking to lose weight and improve my fitness',
    'I want to develop a growth mindset and increase my self-confidence',
    'I want to enhance my leadership skills and inspire others',
  ];

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(Message(text: text, isUser: true, timestamp: DateTime.now()));
    });
    _messageController.clear();

    // Scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    // Simulate bot response
    Future.delayed(const Duration(seconds: 1), () {
      final resp = _getBotResponse(text);

      // resp contains 'text' and optional 'programs'
      setState(() {
        _messages.add(Message(
          text: resp['text'] as String,
          isUser: false,
          timestamp: DateTime.now(),
          programs: resp['programs'] as List<Map<String, String>>?,
        ));
      });

      // Scroll to bottom again
      Future.delayed(const Duration(milliseconds: 150), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    });
  }

  Map<String, Object?> _getBotResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();

    String? intent;

    // If the user tapped a starter prompt, map it directly to an intent
    final Map<int, String> _starterIntentMap = {
      0: 'sommeil',
      1: 'fitness',
      2: 'confiance',
      3: 'leadership',
    };
    for (var i = 0; i < _starterPrompts.length; i++) {
      final sp = _starterPrompts[i].toLowerCase();
      if (lowerMessage.contains(sp) || sp.contains(lowerMessage) || lowerMessage == sp) {
        intent = _starterIntentMap[i];
        break;
      }
    }

    // Fallback intent detection from message content
    if (intent == null) {
      if (lowerMessage.contains('relaxation') || lowerMessage.contains('détente')) {
        intent = 'relaxation';
      } else if (lowerMessage.contains('concentration') || lowerMessage.contains('focus')) {
        intent = 'concentration';
      } else if (lowerMessage.contains('sommeil') || lowerMessage.contains('dormir') || lowerMessage.contains('sleep')) {
        intent = 'sommeil';
      } else if (lowerMessage.contains('stress')) {
        intent = 'stress';
      } else if (lowerMessage.contains('confiance') || lowerMessage.contains('confidence')) {
        intent = 'confiance';
      } else if (lowerMessage.contains('fitness') || lowerMessage.contains('weight') || lowerMessage.contains('perdre')) {
        intent = 'fitness';
      } else if (lowerMessage.contains('leadership') || lowerMessage.contains('leader') || lowerMessage.contains('inspire')) {
        intent = 'leadership';
      }
    }

    if (intent != null && _coachAdvice.containsKey(intent)) {
      final snippets = _coachAdvice[intent]!.where((s) => s.trim().isNotEmpty).toList();
      if (snippets.isEmpty) return {'text': 'Désolé, je n\'ai pas de contenu pour ce sujet.', 'programs': null};

      final detailed = snippets.join('\n\n');
      final programs = _programRecommendations[intent];
      return {'text': detailed, 'programs': programs};
    }

    return {
      'text': 'Je peux aider avec relaxation, concentration, sommeil, gestion du stress, confiance en soi, fitness ou leadership. Lequel voulez-vous explorer?',
      'programs': null
    };
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final userName = user?.name ?? 'James';
    final initials = userName.split(' ').where((s) => s.isNotEmpty).map((s) => s[0]).take(2).join().toUpperCase();
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF3F4F8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        title: const Text(
          'Coach AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Starter prompts area (stacked vertical cards like the design)
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.blueAccent,
                        child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hi, $userName', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          const Text('How can I help you today?', style: TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'Prompts to get you started',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Stacked prompt cards
                  ..._starterPrompts.map((prompt) {
                    return GestureDetector(
                      onTap: () {
                        _messageController.text = prompt;
                        _sendMessage();
                      },
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.blue.shade100),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0,2))],
                        ),
                        child: Text(
                          prompt,
                          style: const TextStyle(fontSize: 14, color: Colors.black87),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(currentIndex: 2),
    );
  }

  Widget _buildMessageBubble(Message message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: message.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            decoration: BoxDecoration(
              color: message.isUser ? Colors.blue.shade400 : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: message.isUser ? const Radius.circular(16) : const Radius.circular(4),
                bottomRight: message.isUser ? const Radius.circular(4) : const Radius.circular(16),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              message.text,
              style: TextStyle(
                color: message.isUser ? Colors.white : Colors.black87,
                fontSize: 14,
              ),
            ),
          ),

          // If this message includes program suggestions, render them as cards
          if (message.programs != null && message.programs!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                children: message.programs!.map((p) {
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    width: MediaQuery.of(context).size.width * 0.9,
                    child: Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: ListTile(
                        leading: InkWell(
                          onTap: () => context.go('/programs'),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.play_circle_fill, color: Colors.blue),
                          ),
                        ),
                        title: Text(p['title'] ?? ''),
                        subtitle: Text('${p['author'] ?? ''}\n${p['meta'] ?? ''}'),
                        isThreeLine: true,
                        onTap: () {
                          // Navigate to programs screen (could be enhanced to open specific program)
                          context.go('/programs');
                        },
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Tapez votre message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(24),
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}