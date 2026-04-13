import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:checked/features/attendance/data/attendance_repository.dart';

class EmployeeDetailScreen extends StatefulWidget {
  final int userId;
  final String name;
  final String email;

  const EmployeeDetailScreen({
    super.key,
    required this.userId,
    required this.name,
    required this.email,
  });

  @override
  State<EmployeeDetailScreen> createState() => _EmployeeDetailScreenState();
}

class _EmployeeDetailScreenState extends State<EmployeeDetailScreen> {
  final AttendanceRepository _repo = AttendanceRepository();
  List<dynamic> _userHistory = [];
  bool _isLoading = true;

  final Color clrAdmin = const Color(0xFF7B1B3B);
  final Color clrT3 = const Color(0xFFA08C95);

  @override
  void initState() {
    super.initState();
    _fetchUserHistory();
  }

  Future<void> _fetchUserHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token') ?? '';

      // Appel au endpoint /attendance/history/{userId}
      final result = await _repo.getUserHistoryAdmin(token, widget.userId);

      setState(() {
        _userHistory = result;
        _isLoading = false;
      });
    } catch (e) {
      // ✅ On vérifie si l'écran est toujours affiché avant de rafraîchir
      if (mounted) {
        setState(() => _isLoading = false);
      }
      debugPrint("Erreur: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBFC),
      body: CustomScrollView(
        slivers: [_buildAppBar(), _buildStatCards(), _buildHistoryList()],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 180.0,
      pinned: true,
      elevation: 0,
      backgroundColor: const Color(0xFFFDFBFC),
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.black,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 24, bottom: 20),
        title: Row(
          // Utilisation d'une Row pour aligner l'avatar et le texte
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            CircleAvatar(
              radius: 18, // Taille adaptée pour le titre
              backgroundColor: clrAdmin.withOpacity(0.1),
              child: Text(
                widget.name[0].toUpperCase(),
                style: TextStyle(
                  color: clrAdmin,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name,
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1C1014),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    widget.email,
                    style: GoogleFonts.dmSans(
                      color: clrAdmin,
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 12,
                    height: 2,
                    decoration: BoxDecoration(
                      color: clrAdmin,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        background: Padding(
          padding: const EdgeInsets.only(left: 60, top: 50),
          child: Text(
            "EMPLOYÉ ACTIF",
            style: GoogleFonts.dmSans(
              color: clrAdmin,
              fontWeight: FontWeight.w900,
              fontSize: 10,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    if (_isLoading) {
      return const SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFF7B1B3B)),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final item = _userHistory[index];

          // Formatage de la date
          DateTime date = DateTime.parse(item['date']).toLocal();
          String formattedDate = DateFormat(
            'EEEE d MMMM',
            'fr_FR',
          ).format(date);
          formattedDate =
              formattedDate[0].toUpperCase() + formattedDate.substring(1);

          // Formatage des heures
          String checkIn = _formatTime(item['check_in']);
          String checkOut = _formatTime(item['check_out']);

          return _buildHistoryCard(
            formattedDate,
            "$checkIn — $checkOut",
            item['status'],
          );
        }, childCount: _userHistory.length),
      ),
    );
  }

  String _formatTime(dynamic time) {
    if (time == null) return "--:--";
    String t = time.toString();
    if (t.contains('T'))
      return DateFormat('HH:mm').format(DateTime.parse(t).toLocal());
    return t.length >= 5 ? t.substring(0, 5) : t;
  }

  Widget _buildHistoryCard(String date, String range, String status) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: clrAdmin.withOpacity(0.05)),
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
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                range,
                style: GoogleFonts.dmMono(color: clrT3, fontSize: 12),
              ),
            ],
          ),
          _buildStatusBadge(status),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status.toLowerCase()) {
      case 'late':
        bgColor = const Color(0xFFFFEDD5); // Orange clair
        textColor = const Color(0xFFB45309); // Orange foncé
        label = "Retard";
        break;
      case 'absent':
        bgColor = const Color(0xFFFFE4E6); // Rouge clair
        textColor = const Color(0xFFE11D48); // Rouge foncé
        label = "Absent";
        break;
      case 'present':
      default:
        bgColor = const Color(0xFFEAF3DE); // Vert clair
        textColor = const Color(0xFF639922); // Vert foncé
        label = "Présent";
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatCards() {
    // Calculs basés sur ta liste _userHistory
    int presences = _userHistory.where((e) => e['status'] == 'present').length;
    int retards = _userHistory.where((e) => e['status'] == 'late').length;
    int absences = _userHistory.where((e) => e['status'] == 'absent').length;

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Row(
          children: [
            _buildStatItem(
              "Présents",
              presences.toString(),
              const Color.fromARGB(255, 3, 153, 41),
            ),
            const SizedBox(width: 12),
            _buildStatItem(
              "Retards",
              retards.toString(),
              const Color.fromARGB(255, 224, 97, 0),
            ),
            const SizedBox(width: 12),
            _buildStatItem(
              "Absences",
              absences.toString(),
              const Color(0xFFE11D48),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.05),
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
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 10,
                color: const Color(0xFFA08C95),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
