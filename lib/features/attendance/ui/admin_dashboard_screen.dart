import 'package:checked/features/attendance/data/attendance_repository.dart';
import 'package:checked/features/attendance/ui/daily_attendance_screen.dart';
import 'package:checked/features/attendance/ui/employee_detail_screen.dart';
import 'package:checked/features/attendance/ui/employee_management_screen.dart';
import 'package:checked/features/attendance/ui/qr_ode_screen.dart';
import 'package:checked/features/auth/ui/login_biometric_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AttendanceRepository _attendanceRepo = AttendanceRepository();
  List<dynamic> _allRecords = [];
  bool _isLoading = true;

  // Couleurs administratives (Maquette)
  final Color clrAdmin = const Color(0xFF7B1B3B); // Bordeaux
  final Color clrGn2 = const Color(0xFF639922); // Vert
  final Color clrT3 = const Color(0xFFA08C95); // Gris texte

  @override
  void initState() {
    super.initState();
    _fetchAdminData();
  }

  Future<void> _fetchAdminData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? authToken = prefs.getString('auth_token');
    if (authToken == null) return;

    try {
      // Appel à ta route /admin/attendance-records
      final result = await _attendanceRepo.getAllHistoryFull(
        authToken: authToken,
      );
      if (mounted) {
        setState(() {
          _allRecords = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    await _fetchAdminData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBFC),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF7B1B3B)),
            )
          : RefreshIndicator(
              color: clrAdmin,
              backgroundColor: Colors.white,
              onRefresh: _onRefresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  _buildAdminAppBar(),
                  _buildQuickStats(),
                  _buildRecordsList(),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => EmployeeManagementScreen(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: clrAdmin,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                "Présences",
                                style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => QRCodeScreen(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: clrGn2,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                "Générer QR",
                                style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Supprimer le token
    await prefs.remove('auth_token');

    // 2. Rediriger vers l'écran de connexion (Login)
    if (mounted) {
      // On utilise pushReplacement pour vider la pile de navigation
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LoginBiometricScreen()),
      );
    }
  }

  Widget _buildAdminAppBar() {
    return SliverAppBar(
      expandedHeight: 90.0,
      pinned: true,
      elevation: 0,
      backgroundColor: const Color(0xFFFDFBFC),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: IconButton(
            onPressed: _handleLogout, // Appel de la fonction de déconnexion
            icon: Icon(Icons.logout_rounded, color: clrAdmin, size: 22),
            tooltip: "Se déconnecter",
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 24, bottom: 6),
        title: Text(
          "Tableau de bord",
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.bold,
            color: Colors.black,
            fontSize: 20,
          ),
        ),
        background: Padding(
          padding: const EdgeInsets.only(left: 24, top: 60),
          child: Text(
            "VUE D'ENSEMBLE",
            style: GoogleFonts.dmSans(
              color: clrAdmin,
              fontWeight: FontWeight.w900,
              fontSize: 11,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    final stats = [
      {
        'value': '${_allRecords.length}',
        'label': 'Total Logs',
        'icon': Icons.list_alt_rounded,
        'color': Colors.blue,
      },
      {
        'value': '${_allRecords.where((e) => e['status'] == 'present').length}',
        'label': 'Présents',
        'icon': Icons.check_circle_rounded,
        'color': Colors.green,
      },
      {
        'value': '${_allRecords.where((e) => e['status'] == 'late').length}',
        'label': 'Retards',
        'icon': Icons.access_time_rounded,
        'color': Colors.orange,
      },
      {
        'value': '${_allRecords.where((e) => e['status'] == 'absent').length}',
        'label': 'Absents',
        'icon': Icons.cancel_rounded,
        'color': Colors.red,
      },
    ];

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true, // Très important ici
          physics:
              const NeverScrollableScrollPhysics(), // Laisse le scroll au CustomScrollView
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.8, // Ajuste selon la taille de tes textes
          children: stats.map((stat) {
            final color = stat['color'] as Color;
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      stat['icon'] as IconData,
                      color: color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stat['value'] as String,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        Text(
                          stat['label'] as String,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildRecordsList() {
    // On limite la liste aux 2 premiers éléments
    final displayRecords = _allRecords.take(2).toList();

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            // Si on a parcouru les 2 items, on affiche le bouton "Voir plus"
            if (index == displayRecords.length) {
              return Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 20),
                child: Center(
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DailyAttendanceScreen(),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: clrAdmin,
                      size: 20,
                    ),
                    label: Text(
                      "Voir plus",
                      style: GoogleFonts.dmSans(
                        color: clrAdmin,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: clrAdmin.withOpacity(0.07),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              );
            }

            // Données de l'item actuel parmi les 2 sélectionnés
            final item = displayRecords[index];
            final userData = item['user'] ?? {};
            final int userId = int.tryParse(item['user_id'].toString()) ?? 0;
            final String name = userData['name'] ?? "Employé #$userId";
            final String email = userData['email'] ?? "";

            DateTime date = _safeParseDate(item['date']);
            String formattedDate = DateFormat(
              'dd MMM yyyy',
              'fr_FR',
            ).format(date);
            String timeRange =
                "${_formatT(item['check_in'])} — ${_formatT(item['check_out'])}";

            return GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EmployeeDetailScreen(
                      userId: userId,
                      name: name,
                      email: email,
                    ),
                  ),
                );
              },
              child: _buildAdminHistoryCard(
                name: name,
                date: formattedDate,
                time: timeRange,
                status: item['status'] ?? 'present',
              ),
            );
          },
          // Très important : le nombre d'éléments est la taille de displayRecords + le bouton
          childCount: displayRecords.length + 1,
        ),
      ),
    );
  }

  String _formatT(dynamic t) {
    if (t == null) return "--:--";
    String s = t.toString();
    if (s.contains('T'))
      return DateFormat('HH:mm').format(DateTime.parse(s).toLocal());
    if (s.contains(':')) return s.substring(0, 5);
    return "--:--";
  }

  DateTime _safeParseDate(dynamic dateValue) {
    if (dateValue == null) return DateTime.now();
    try {
      return DateTime.parse(dateValue.toString());
    } catch (e) {
      return DateTime.now();
    }
  }

  Widget _buildAdminHistoryCard({
    required String name,
    required String date,
    required String time,
    required String status,
  }) {
    final Map<String, dynamic> statusStyle =
        {
          'present': {
            'label': 'PRESENT',
            'bgColor': const Color(0xFFEAF3DE), // Vert clair
            'textColor': clrGn2,
          },
          'late': {
            'label': 'RETARD',
            'bgColor': const Color.fromARGB(
              255,
              255,
              238,
              228,
            ), // Rouge/Rose clair
            'textColor': const Color.fromARGB(255, 240, 88, 0),
          },
          'absent': {
            'label': 'ABSENT',
            'bgColor': const Color(0xFFFEE2E2), // Rouge plus vif ou Gris
            'textColor': Colors.red.shade700,
          },
        }[status.toLowerCase()] ??
        {
          // Valeur par défaut si status inconnu
          'label': status.toUpperCase(),
          'bgColor': Colors.grey.shade200,
          'textColor': Colors.grey.shade700,
        };
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: clrAdmin.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: clrAdmin.withOpacity(0.1),
            child: Text(
              name[0].toUpperCase(),
              style: TextStyle(color: clrAdmin, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  "$date • $time",
                  style: GoogleFonts.dmSans(color: clrT3, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: statusStyle['bgColor'],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              statusStyle['label'],
              style: GoogleFonts.dmSans(
                color: statusStyle['textColor'],
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
