import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/ai_fab.dart';
import '../community/community_screen.dart';
import '../games/games_hub_screen.dart';
import '../home/home_screen.dart';
import '../interactive/ai_tutor_screen.dart';
import '../library/library_screen.dart';
import '../profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _openAiTutor() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AiTutorScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ctrl = context.watch<AppController>();

    // Show celebratory snackbar when a new badge is unlocked
    final newBadge = ctrl.consumeBadgeUnlock();
    if (newBadge != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.military_tech_rounded, color: Colors.amber),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.isFa
                        ? 'آفرین! نشان «$newBadge» باز شد!'
                        : 'Awesome! Badge "$newBadge" unlocked!',
                  ),
                ),
              ],
            ),
          ),
        );
      });
    }

    final pages = [
      HomeScreen(onSwitchTab: (i) => setState(() => _index = i)),
      const LibraryScreen(),
      const GamesHubScreen(),
      const CommunityScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      // Positioned cleanly above the bottom navigation bar so it never obstructs items.
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: AiOrbFab(
          animate: !ctrl.settings.reduceAnimations,
          tooltip: l10n.t('ai_assistant'),
          onTap: _openAiTutor,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.t('nav_home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book_rounded),
            label: l10n.t('nav_library'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.sports_esports_outlined),
            selectedIcon: const Icon(Icons.sports_esports_rounded),
            label: l10n.t('nav_games'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.forum_outlined),
            selectedIcon: const Icon(Icons.forum_rounded),
            label: l10n.t('nav_community'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.t('nav_profile'),
          ),
        ],
      ),
    );
  }
}
