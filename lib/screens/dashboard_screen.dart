import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../constants/app_strings.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/bottom_navigation_bar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class VideoCard extends StatefulWidget {
  final String url;
  const VideoCard({Key? key, required this.url}) : super(key: key);

  @override
  State<VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<VideoCard> {
  late VideoPlayerController _controller;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.network(widget.url);

_controller.initialize().then((_) {
  _chewieController = ChewieController(
    videoPlayerController: _controller,
    autoPlay: true,
    looping: false,
  );
  if (mounted) setState(() {});
});
  }

  @override
  void dispose() {
   
    _chewieController?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized || _chewieController == null) {
  return const Center(child: CircularProgressIndicator());
    }
  return Chewie(controller: _chewieController!);
  }
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _coachAiController = TextEditingController();
  
  int _currentProgramIndex = 0;
  int _currentMeditationIndex = 0;
  late final ScrollController _programsScrollController;
  late final ScrollController _meditationsScrollController;
  String _selectedCoachAiSuggestion = '';

  final List<String> _baseSuggestions = [
    'Relaxation',
    'Concentration',
    'Sommeil profond',
    'Gestion du stress',
    'Confiance en soi',
  ];

  final Map<String, List<String>> _coachAdvice = {
    'Relaxation': [
      '🧘 Exercice 1: Respiration 4-7-8',
      'Inspirez pendant 4 secondes, retenez 7 secondes, expirez 8 secondes.',
      '',
      '🌿 Exercice 2: Détente musculaire progressive',
      'Contractez puis relâchez chaque groupe de muscles pendant 5-10 secondes.',
      '',
      '💆 Conseil: Pratiquez 10 minutes par jour pour des résultats optimaux.',
    ],
    'Concentration': [
      '🎯 Exercice 1: Focus sur un point',
      'Fixez un point pendant 5 minutes sans distractions.',
      '',
      '🧠 Exercice 2: Méditation de pleine conscience',
      'Concentrez-vous uniquement sur votre respiration pendant 10 minutes.',
      '',
      '⏱️ Conseil: Pratiquez le matin pour une meilleure concentration toute la journée.',
    ],
    'Sommeil profond': [
      '😴 Exercice 1: Relaxation avant le coucher',
      'Écoutez une méditation guidée 15 minutes avant de dormir.',
      '',
      '🌙 Exercice 2: Technique 10-3-2-1-0',
      '10h avant: pas de caféine, 3h avant: no food, 2h avant: pas d\'écran...',
      '',
      '💤 Conseil: Maintenez un horaire de sommeil régulier.',
    ],
    'Gestion du stress': [
      '😌 Exercice 1: Grounding technique 5-4-3-2-1',
      'Identifiez 5 choses que vous voyez, 4 que vous touchez, etc.',
      '',
      '🧩 Exercice 2: Box breathing',
      'Inspirez-retenez-expirez-patientez pour 4 secondes chacun.',
      '',
      '✨ Conseil: Pratiquez lorsque le stress commence à augmenter.',
    ],
    'Confiance en soi': [
      '💪 Exercice 1: Auto-affirmations positives',
      'Répétez: "Je suis capable, je suis fort(e)".',
      '',
      '🌟 Exercice 2: Visualisation positive',
      'Imaginez-vous réussissant votre objectif en détail.',
      '',
      '🎯 Conseil: Pratiquez 5 minutes chaque matin.',
    ],
  };

  // Single featured video for quick testing (inline playback in dashboard)
  bool _isInlinePlaying = false;
  final Map<String, String> _featuredVideo = {
    'title': 'Respiration guidée',
    'duration': '5:32',
    'icon': '🫁',
    'thumbnail': 'assets/images/v1.png',
    'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
  };

  final List<Map<String, String>> _programs = [
    {
      'title': 'The 6 Phase Meditation',
      'author': 'Vishen',
      'image': 'assets/images/p1.png',
      'students': '136,126',
      'lessons': '7 lessons',
    },
    {
      'title': 'Chakra Alignment Flow',
      'author': 'Sarah Chen',
      'image': 'assets/images/p2.png',
      'students': '98,542',
      'lessons': '8 lessons',
    },
    {
      'title': 'Deep Sleep Journey',
      'author': 'Dr. Marcus',
      'image': 'assets/images/p3.png',
      'students': '215,789',
      'lessons': '6 lessons',
    },
  ];

  final List<Map<String, dynamic>> _meditationsForToday = [
    {
      'title': '3x3 Present in the Moment',
      'author': 'Dina Proctor',
      'image': 'assets/images/m1.png',
      'duration': '3m',
      'timeCategory': 'UNDER 5 MINS',
      'rating': '4.5',
    },
    {
      'title': 'Clearing Mental Clutter With Sacred Geometry',
      'author': 'Jeffrey Allen',
      'image': 'assets/images/m2.png',
      'duration': '7m',
      'timeCategory': 'UNDER 10 MINS',
      'rating': '4.8',
    },
    {
      'title': 'Shifting Your Paradigm',
      'author': 'Bob Proctor',
      'image': 'assets/images/m3.png',
      'duration': '12m',
      'timeCategory': 'UNDER 15 MINS',
      'rating': '4.7',
    },
    {
      'title': 'Energy Boost Session',
      'author': 'Lisa Hall',
      'image': 'assets/images/m4.png',
      'duration': '8m',
      'timeCategory': 'UNDER 10 MINS',
      'rating': '4.6',
    },
  ];

  @override
  void initState() {
    super.initState();
    _programsScrollController = ScrollController();
    _meditationsScrollController = ScrollController();
  }

  @override
  void dispose() {
    _programsScrollController.dispose();
    _meditationsScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final username = authProvider.currentUser?.name ?? AppStrings.getTranslation(localeProvider.localeCode, 'user');

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: CircleAvatar(
            backgroundColor: Colors.blue.shade100,
            child: Text(
              username.isNotEmpty ? username[0].toUpperCase() : 'U',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bonjour, $username',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 2),
            Text(
              AppStrings.getTranslation(localeProvider.localeCode, 'ready_session'),
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _showLanguageSelector(context),
            icon: Text(
              localeProvider.flag,
              style: const TextStyle(fontSize: 24),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none, size: 26),
          ),
          IconButton(
            onPressed: () async {
              await authProvider.signOut();
              if (!mounted) return;
              GoRouter.of(context).go('/auth');
            },
            icon: const Icon(Icons.logout, size: 26),
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          color: const Color(0xFFF7F9FC),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bonjour, ${authProvider.currentUser?.name ?? AppStrings.getTranslation(localeProvider.localeCode, 'user')}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppStrings.getTranslation(localeProvider.localeCode, 'ready_session'),
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 38,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          onPressed: () {},
                          child: Text(
                            AppStrings.getTranslation(localeProvider.localeCode, 'explore'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _coachAiController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: AppStrings.getTranslation(localeProvider.localeCode, 'coach_ai_hint'),
                    prefixIcon: const Icon(Icons.smart_toy),
                    suffixIcon: _selectedCoachAiSuggestion.isNotEmpty
                        ? IconButton(
                            iconSize: 24,
                            icon: const Icon(
                              Icons.check_circle,
                              color: Colors.blue,
                            ),
                            onPressed: () {
                              _showCoachAdviceDialog(
                                _selectedCoachAiSuggestion,
                              );
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Coach AI Carousel
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _baseSuggestions.length,
                    itemBuilder: (context, index) {
                      final suggestion = _baseSuggestions[index];
                      final isSelected =
                          _selectedCoachAiSuggestion == suggestion;
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedCoachAiSuggestion = suggestion;
                              _coachAiController.text = suggestion;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: isSelected
                                  ? LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.blue.shade200,
                                        Colors.blue.shade400,
                                      ],
                                    )
                                  : LinearGradient(
                                      colors: [Colors.white, Colors.white],
                                    ),
                              border: Border.all(
                                color: Colors.blue.shade300.withOpacity(0.6),
                                width: isSelected ? 0 : 1,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                if (isSelected)
                                  BoxShadow(
                                    color: Colors.blue.withOpacity(0.4),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                // Effet de brillance
                                if (isSelected)
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      height: 2,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.white.withOpacity(0.6),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      suggestion,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.grey.shade800,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Live session title removed as requested
                const SizedBox(height: 10),
                const Text(
                  'Shorts vidéos gratuits',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                // Single featured video inline player (no modal)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: _isInlinePlaying
                      ? Column(
                          key: const ValueKey('player'),
                          children: [
                            AspectRatio(
                              aspectRatio: 16 / 9,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Stack(
                                  children: [
                                    VideoCard(url: _featuredVideo['videoUrl']!),
                                    Positioned(
                                      top: 12,
                                      right: 12,
                                      child: GestureDetector(
                                        onTap: () => setState(() => _isInlinePlaying = false),
                                        child: Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(0.45),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.close, color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _featuredVideo['title']!,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 12),
                          ],
                        )
                      : GestureDetector(
                          key: const ValueKey('thumbnail'),
                          onTap: () => setState(() => _isInlinePlaying = true),
                          child: Container(
                            height: 200,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: Image.asset(
                                      _featuredVideo['thumbnail']!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade300),
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [Colors.transparent, Colors.black.withOpacity(0.45)],
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Container(
                                      width: 72,
                                      height: 72,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.9),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.play_arrow, size: 40, color: Colors.black),
                                    ),
                                  ),
                                  Positioned(
                                    left: 12,
                                    bottom: 12,
                                    right: 12,
                                    child: Text(
                                      _featuredVideo['title']!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 18),

                // Your Programs
                const Text(
                  'Your programs',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Column(
                  children: [
                    SizedBox(
                      height: 200,
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (scrollNotification) {
                          if (scrollNotification is ScrollUpdateNotification) {
                            final offset = _programsScrollController.offset;
                            final index = (offset / 280).round();
                            if (index != _currentProgramIndex) {
                              setState(
                                () => _currentProgramIndex = index.clamp(
                                  0,
                                  _programs.length - 1,
                                ),
                              );
                            }
                          }
                          return false;
                        },
                        child: ListView.builder(
                          controller: _programsScrollController,
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _programs.length,
                          itemBuilder: (context, index) {
                            final program = _programs[index];
                            return _buildProgramCard(
                              title: program['title']!,
                              author: program['author']!,
                              image: program['image']!,
                              students: program['students']!,
                              lessons: program['lessons']!,
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _programs.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: _currentProgramIndex == index ? 24 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: _currentProgramIndex == index
                                ? Colors.blue.shade400
                                : Colors.grey.shade300,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Your Meditation for Today
                const Text(
                  'Your meditation for today',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Column(
                  children: [
                    SizedBox(
                      height: 200,
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (scrollNotification) {
                          if (scrollNotification is ScrollUpdateNotification) {
                            final offset = _meditationsScrollController.offset;
                            final index = (offset / 180).round();
                            if (index != _currentMeditationIndex) {
                              setState(
                                () => _currentMeditationIndex = index.clamp(
                                  0,
                                  _meditationsForToday.length - 1,
                                ),
                              );
                            }
                          }
                          return false;
                        },
                        child: ListView.builder(
                          controller: _meditationsScrollController,
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _meditationsForToday.length,
                          itemBuilder: (context, index) {
                            final meditation = _meditationsForToday[index];
                            return _buildMeditationCard(
                              context: context,
                              title: meditation['title']!,
                              author: meditation['author']!,
                              image: meditation['image']!,
                              duration: meditation['duration']!,
                              timeCategory: meditation['timeCategory']!,
                              rating: meditation['rating']!,
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _meditationsForToday.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: _currentMeditationIndex == index ? 24 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: _currentMeditationIndex == index
                                ? Colors.blue.shade400
                                : Colors.grey.shade300,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Coaching calendar
                const Text(
                  'Calendrier de coaching',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60',
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Siham Coach: Certified Lüscher Color Test Practitioner',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            elevation: 4,
                          ),
                          onPressed: () {
                            context.go('/human-coach');
                          },
                          child: const Text(
                            'Discover his Profil',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(currentIndex: 0),
    );
  }

  void _showLanguageSelector(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    const languageOptions = {
      'fr': 'Français',
      'en': 'English',
      'ar': 'العربية',
    };

    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: languageOptions.entries.map((entry) {
              return ListTile(
                leading: Text(
                  {'fr': '🇫🇷', 'en': '🇺🇸', 'ar': '🇸🇦'}[entry.key] ?? '🌍',
                  style: const TextStyle(fontSize: 24),
                ),
                title: Text(entry.value),
                trailing: localeProvider.localeCode == entry.key
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  localeProvider.setLocale(entry.key);
                  Navigator.of(context).pop();
                  setState(() {}); // Rebuild to apply language changes
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showCoachAdviceDialog(String suggestion) {
    final advice = _coachAdvice[suggestion] ?? [];

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.blue.shade200, Colors.blue.shade400],
            ),
          ),
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 80),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Conseils pour $suggestion',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ...advice.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          entry.value,
                          style: TextStyle(
                            color: entry.value.isEmpty
                                ? Colors.transparent
                                : Colors.white,
                            fontSize:
                                entry.value.startsWith('🧘') ||
                                    entry.value.startsWith('🎯') ||
                                    entry.value.startsWith('😴') ||
                                    entry.value.startsWith('😌') ||
                                    entry.value.startsWith('💪')
                                ? 16
                                : 14,
                            fontWeight:
                                entry.value.startsWith('🧘') ||
                                    entry.value.startsWith('🎯') ||
                                    entry.value.startsWith('😴') ||
                                    entry.value.startsWith('😌') ||
                                    entry.value.startsWith('💪')
                                ? FontWeight.bold
                                : FontWeight.normal,
                            height: 1.5,
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
              // Bouton fermer
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
              // Bouton valider en bas
              Positioned(
                bottom: 16,
                left: 24,
                right: 24,
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Commencer',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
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

  





  Widget _buildProgramCard({
    required String title,
    required String author,
    required String image,
    required String students,
    required String lessons,
  }) {
    return GestureDetector(
      onTap: () {
        context.push('/programs');
      },
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Image.asset(
              image,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.grey.shade300,
                  child: Icon(
                    Icons.image,
                    color: Colors.grey.shade500,
                    size: 50,
                  ),
                );
              },
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Popular',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        author,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.person,
                            size: 14,
                            color: Colors.white.withOpacity(0.8),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            students,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            Icons.play_circle,
                            size: 14,
                            color: Colors.white.withOpacity(0.8),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            lessons,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildMeditationCard({
    required BuildContext context,
    required String title,
    required String author,
    required String image,
    required String duration,
    required String timeCategory,
    required String rating,
  }) {
    return GestureDetector(
      onTap: () {
        context.push('/meditations');
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Image.asset(
                image,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: Colors.grey.shade400,
                    child: Icon(
                      Icons.image,
                      color: Colors.grey.shade600,
                      size: 40,
                    ),
                  );
                },
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade300.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        timeCategory,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.star, size: 12, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              rating,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '• $duration',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
