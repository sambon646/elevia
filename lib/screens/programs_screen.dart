import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/bottom_navigation_bar.dart';

class ProgramsScreen extends StatefulWidget {
  const ProgramsScreen({super.key});

  @override
  State<ProgramsScreen> createState() => _ProgramsScreenState();
}

class _ProgramsScreenState extends State<ProgramsScreen> {
  final List<Map<String, String>> _blockOne = [
    {
      'title': 'The 6 Phase Meditation',
      'image': 'assets/images/programs/soul-1.jpg',
      'duration': '4–6 weeks',
    },
    {
      'title': 'Chakra Alignment Flow',
      'image': 'assets/images/programs/career-1.jpg',
      'duration': '4–6 weeks',
    },
    {
      'title': 'Deep Sleep Journey',
      'image': 'assets/images/programs/entrepreneur-1.jpg',
      'duration': '4–6 weeks',
    },
  ];

  final List<Map<String, String>> _blockTwo = [
    {
      'title': 'Mindset Mastery',
      'image': 'assets/images/programs/relationships-1.jpg',
      'duration': '4–6 weeks',
    },
    {
      'title': 'Peak Performance',
      'image': 'assets/images/programs/career-1.jpg',
      'duration': '4–6 weeks',
    },
    {
      'title': 'Emotional Freedom',
      'image': 'assets/images/programs/entrepreneur-1.jpg',
      'duration': '4–6 weeks',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.white),
          onPressed: () => context.go('/dashboard'),
        ),
        centerTitle: true,
        title: const Text('Programs', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        children: [
          // Background image to give a premium feel
          Positioned.fill(
            child: Image.asset(
              'assets/images/programs/bg-soul.jpg',
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.35),
              colorBlendMode: BlendMode.darken,
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero section
                  const SizedBox(height: 8),
                  const Text(
                    'Transform Your Life with Premium Coaching',
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'A guided journey designed to unlock your potential, accelerate your growth, and create lasting change.',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Why invest in coaching? Because clarity, accountability, and expert guidance are the fastest way to achieve lasting transformation.',
                    style: TextStyle(color: Colors.white70, fontSize: 14, fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 24),

                  // Block 1 carousel
                  const Text('Featured Programs', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 300,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _blockOne.length,
                      itemBuilder: (context, index) {
                        final item = _blockOne[index];
                        return Padding(
                          padding: EdgeInsets.only(right: index == _blockOne.length - 1 ? 0 : 14),
                          child: ProgramCard(
                            title: item['title']!,
                            image: item['image']!,
                            duration: item['duration']!,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Block 2 carousel
                  const Text('Recommended For You', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 300,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _blockTwo.length,
                      itemBuilder: (context, index) {
                        final item = _blockTwo[index];
                        return Padding(
                          padding: EdgeInsets.only(right: index == _blockTwo.length - 1 ? 0 : 14),
                          child: ProgramCard(
                            title: item['title']!,
                            image: item['image']!,
                            duration: item['duration']!,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 36),
                  Center(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 8,
                      ),
                      onPressed: () {
                        // Primary CTA
                      },
                      child: const Text('Reserve Your Spot Today', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
            ],
          ),
          bottomNavigationBar: const CustomBottomNavigationBar(currentIndex: 1),
        );
  }
}

class ProgramCard extends StatefulWidget {
  final String title;
  final String image;
  final String duration;

  const ProgramCard({Key? key, required this.title, required this.image, required this.duration}) : super(key: key);

  @override
  State<ProgramCard> createState() => _ProgramCardState();
}

class _ProgramCardState extends State<ProgramCard> with SingleTickerProviderStateMixin {
  bool _showUnlock = false;
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _toggleUnlock() {
    setState(() {
      _showUnlock = !_showUnlock;
      if (_showUnlock) {
        _anim.forward();
      } else {
        _anim.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleUnlock,
      child: Container(
        width: 280,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Image.asset(
                widget.image,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.6)]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(height: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(widget.duration, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),

              // Unlock button that slides in
              Positioned(
                left: 16,
                right: 16,
                bottom: 12,
                child: SizeTransition(
                  sizeFactor: CurvedAnimation(parent: _anim, curve: Curves.easeOut),
                  axisAlignment: -1.0,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      // Placeholder unlock action
                    },
                    child: const Text('Unlock', style: TextStyle(fontWeight: FontWeight.bold)),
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
