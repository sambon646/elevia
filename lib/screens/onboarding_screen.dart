import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final Map<String, List<String>> categories = {
    'Mind': ['Positive Optimism', 'Happiness', 'Flow', 'Speed Learning', 'Mind Management', 'Cognition', 'Confidence', 'Emotional Mastery'],
    'Relationships': ['Healing Heartbreak', 'Better Sex', 'Social Life & Relationships', 'Parenting'],
    'Health': ['Fitness', 'Sleep', 'Nutrition'],
    'Career': ['Focus', 'Resilience', 'Productivity'],
    'Spirituality': ['Self-Love', 'Mindset', 'Quality of Life'],
  };

  final Set<String> selectedInterests = {};

  final Map<String, IconData> topicIcons = {
    'Positive Optimism': Icons.sentiment_satisfied_alt,
    'Happiness': Icons.celebration,
    'Flow': Icons.water,
    'Speed Learning': Icons.flash_on,
    'Mind Management': Icons.psychology,
    'Cognition': Icons.psychology_alt,
    'Confidence': Icons.thumb_up,
    'Emotional Mastery': Icons.self_improvement,
    'Healing Heartbreak': Icons.favorite,
    'Better Sex': Icons.favorite_border,
    'Social Life & Relationships': Icons.group,
    'Parenting': Icons.child_care,
    'Fitness': Icons.fitness_center,
    'Sleep': Icons.nights_stay,
    'Nutrition': Icons.local_dining,
    'Focus': Icons.center_focus_strong,
    'Resilience': Icons.shield,
    'Productivity': Icons.work,
    'Self-Love': Icons.favorite,
    'Mindset': Icons.lightbulb,
    'Quality of Life': Icons.thumb_up_alt,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade700,
              Colors.blue.shade900,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => context.go('/dashboard'),
                    ),
                    TextButton(
                      onPressed: () => context.go('/dashboard'),
                      child: const Text(
                        'Passer',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'What brings you to Calm?',
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Recommendations based on your goals',
                        style: TextStyle(fontSize: 16, color: Colors.white70),
                      ),
                      const SizedBox(height: 20),
                      ...categories.entries.expand((entry) {
                        final section = entry.key;
                        final items = entry.value;
                        return [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              section,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: items.map((topic) {
                              final bool isSelected = selectedInterests.contains(topic);
                              final bool isPremium = topic == 'Emotional Mastery' || topic == 'Better Sex' || topic == 'Speed Learning';
                              final icon = topicIcons[topic] ?? Icons.star;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    if (isSelected) {
                                      selectedInterests.remove(topic);
                                    } else {
                                      selectedInterests.add(topic);
                                    }
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSelected ? Colors.blue.shade300 : Colors.blue.shade400.withOpacity(0.55),
                                    borderRadius: BorderRadius.circular(28),
                                    border: Border.all(
                                      color: isSelected ? Colors.white : Colors.white70,
                                      width: isSelected ? 1.6 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(icon, size: 16, color: Colors.white),
                                      const SizedBox(width: 6),
                                      Text(
                                        topic,
                                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                                      ),
                                      if (isPremium) ...[
                                        const SizedBox(width: 4),
                                        const Icon(Icons.star, size: 16, color: Colors.amber),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ];
                      }).toList(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                height: 56,
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: selectedInterests.length >= 3 ? Colors.white : Colors.white54,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    elevation: 0,
                  ),
                  onPressed: selectedInterests.length >= 3 ? () => context.go('/dashboard') : null,
                  child: Text(
                    selectedInterests.length >= 3
                        ? 'Continuer'
                        : 'Sélectionnez ${3 - selectedInterests.length} de plus',
                      style: TextStyle(
                        color: selectedInterests.length >= 3 ? Colors.blue.shade900 : Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}