import 'package:checked/features/attendance/data/attendance_repository.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  final AttendanceRepository _attendanceRepo = AttendanceRepository();
  List<dynamic> _history = [];
  bool _isLoading = true;

  // Palette de couleurs précise de la maquette
  final Color clrBx2 = const Color(0xFFC2325F);
  final Color clrGn2 = const Color(0xFF639922);
  final Color clrT2 = const Color(0xFF6B535C);
  final Color clrT3 = const Color(0xFFA08C95);
  final Color bgApp = const Color(0xFFFDFBFC);

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? authToken = prefs.getString('auth_token');
    if (authToken == null) return;

    try {
      final result = await _attendanceRepo.getHistory(authToken: authToken);
      if (mounted) {
        setState(() {
          _history = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      debugPrint("Erreur historique: $e");
    }
  }

  int get countPresent =>
      _history.where((e) => e['status'] == 'present').length;
  int get countLate => _history.where((e) => e['status'] == 'late').length;

  int get countAbsent =>
      _history.where((e) => e['status'] == 'absent').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgApp,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF7B1B3B)),
            )
          : CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildAppBar(),
                _buildStatsHeader(),
                _buildHistoryList(),
              ],
            ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 140.0,
      pinned: true,
      elevation: 0,
      backgroundColor: bgApp,
      centerTitle: false,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.fadeTitle],
        titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
        title: Text(
          "Mon Historique",
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1C1014),
            fontSize: 22,
          ),
        ),
        background: Padding(
          padding: const EdgeInsets.only(left: 24, top: 60),
          child: Text(
            DateFormat(
              'MMMM yyyy',
              'fr_FR',
            ).format(DateTime.now()).toUpperCase(),
            style: GoogleFonts.dmSans(
              color: clrBx2,
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Row(
          children: [
            _buildStatCard(countPresent.toString(), "Présent", clrGn2),
            const SizedBox(width: 12),
            _buildStatCard(countLate.toString(), "Retard", clrBx2),
            const SizedBox(width: 12),
            _buildStatCard(countAbsent.toString(), "Absent", Colors.orangeAccent),
          ],
        ),
      ),
    );
  }

 Widget _buildHistoryList() {
  return SliverPadding(
    padding: const EdgeInsets.all(24),
    sliver: SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final item = _history[index];

        // 1. Formatage de la date (ex: Jeudi 2 Avril)
        DateTime date = DateTime.parse(item['date']).toLocal();
        String formattedDate = DateFormat('EEEE d MMMM', 'fr_FR').format(date);
        formattedDate = formattedDate[0].toUpperCase() + formattedDate.substring(1);

        // 2. Utilisation de ta logique de formatage d'heure
        String formatTime(String? timeStr) {
          if (timeStr == null || timeStr.isEmpty || timeStr == "null") return "--:--";
          try {
            if (timeStr.contains('T')) {
              return DateFormat('HH:mm').format(DateTime.parse(timeStr).toLocal());
            }
            if (timeStr.contains(':')) {
              List<String> parts = timeStr.split(':');
              return "${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}";
            }
          } catch (e) { debugPrint("Erreur heure: $e"); }
          return "--:--";
        }

        String arrival = formatTime(item['check_in']?.toString());
        String departure = formatTime(item['check_out']?.toString());
        String timeRange = "$arrival — $departure";

        // 3. LOGIQUE DES STATUTS HARMONISÉE
        String statusLabel = "Présent";
        String statusType = item['status']?.toString().toLowerCase() ?? 'present';

        // On ajuste le label en fonction des données réelles de pointage
        if (statusType == 'absent') {
          statusLabel = "Absent";
        } else if (statusType == 'late') {
          statusLabel = "Retard";
        } else if (item['check_in'] != null && (item['check_out'] == null || item['check_out'] == "null")) {
          statusLabel = "En cours";
          // On peut forcer le type à 'present' pour le style bleu/vert si besoin
        } else if (item['check_out'] != null) {
          statusLabel = "Terminé";
        }

        return _buildHistoryItem(
          formattedDate,
          timeRange,
          statusLabel,
          statusType, // 'present', 'late', 'absent'
        );
      }, childCount: _history.length),
    ),
  );
}

  Widget _buildStatCard(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF7B1B3B).withOpacity(0.08)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.dmSans(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: GoogleFonts.dmSans(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: clrT3,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(
    String date,
    String time,
    String statusLabel,
    String type,
  ) {
    Color badgeColor;
    Color textColor;

    // Comparaison avec les status de ta base de données
    if (type == "present" || type == "success") {
      badgeColor = const Color(0xFFEAF3DE); // Vert clair
      textColor = clrGn2;
    } else if (type == "late") {
      badgeColor = const Color.fromARGB(255, 254, 224, 199); // Orange clair
      textColor =  Colors.orangeAccent;
    } else {
      badgeColor = const Color(0xFFFFE4E6); // Rouge clair
      textColor = const Color(0xFFE11D48);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF7B1B3B).withOpacity(0.08)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: const Color(0xFF1C1014),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                time,
                style: GoogleFonts.dmMono(
                  color: clrT3,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              statusLabel,
              style: GoogleFonts.dmSans(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
