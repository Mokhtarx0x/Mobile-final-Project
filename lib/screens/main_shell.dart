import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/preferences_service.dart';
import '../services/realtime_db_service.dart';
import '../services/schedule_service.dart';
import '../services/weather_service.dart';
import 'campus_info_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'schedule_screen.dart';

/// Persistent Material 3 navigation shell hosting the four primary student
/// screens: Home (Announcements), Schedule (Offline), Campus Info, and Profile.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.currentUser,
    required this.authService,
    required this.firestoreService,
    required this.realtimeDbService,
    required this.scheduleService,
    required this.preferencesService,
    required this.weatherService,
  });

  final CampusUser currentUser;
  final AuthService authService;
  final FirestoreService firestoreService;
  final RealtimeDbService realtimeDbService;
  final ScheduleService scheduleService;
  final PreferencesService preferencesService;
  final WeatherService weatherService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(realtimeDbService: widget.realtimeDbService),
      ScheduleScreen(scheduleService: widget.scheduleService),
      CampusInfoScreen(weatherService: widget.weatherService),
      ProfileScreen(
        currentUser: widget.currentUser,
        authService: widget.authService,
        firestoreService: widget.firestoreService,
        preferencesService: widget.preferencesService,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny_rounded),
            label: 'Campus',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
