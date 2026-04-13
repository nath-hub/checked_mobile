import 'package:checked/features/attendance/ui/employee_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:checked/features/attendance/data/attendance_repository.dart'; // Ajuste selon ton projet

class EmployeeManagementScreen extends StatefulWidget {
  const EmployeeManagementScreen({super.key});

  @override
  State<EmployeeManagementScreen> createState() =>
      _EmployeeManagementScreenState();
}

class _EmployeeManagementScreenState extends State<EmployeeManagementScreen> {
  final AttendanceRepository _repo = AttendanceRepository();
  Map<String, List<dynamic>> _users = {"active": [], "inactive": []};
  bool _isLoading = true;

  // Couleurs de ta maquette
  final Color clrAdmin = const Color(0xFF7B1B3B);
  final Color clrT3 = const Color(0xFFA08C95);
  final Color bgApp = const Color(0xFFFDFBFC);

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');

    try {
      // Appel à ton endpoint /admin/all-users
      final result = await _repo.getAllUsers(token!);
      if (mounted) {
        setState(() {
          _users = {
            "active": List<dynamic>.from(result['active'] ?? []),
            "inactive": List<dynamic>.from(result['inactive'] ?? []),
          };
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      debugPrint("Erreur chargement utilisateurs: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    int inactiveCount = _users['inactive']?.length ?? 0;

    return Scaffold(
      backgroundColor: bgApp,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF7B1B3B)),
            )
          : CustomScrollView(
              slivers: [
                _buildAppBar(inactiveCount),

                // --- SECTION INACTIFS (Priorité) ---
                if (_users['inactive']!.isNotEmpty) ...[
                  _buildSectionHeader(
                    "EN ATTENTE D'ACTIVATION",
                    const Color(0xFFE11D48),
                  ),
                  _buildUserList(_users['inactive']!),
                ],

                // --- SECTION ACTIFS ---
                if (_users['active']!.isNotEmpty) ...[
                  _buildSectionHeader(
                    "COMPTES ACTIFS",
                    const Color(0xFF639922),
                  ),
                  _buildUserList(_users['active']!),
                ],

                // Espacement en bas
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
    );
  }

  Widget _buildAppBar(int count) {
    return SliverAppBar(
      expandedHeight:
          150.0, // Augmenté pour laisser de la place au compteur et au tiret
      pinned: true,
      elevation: 0,
      backgroundColor: bgApp,
      centerTitle: false,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Comptes employés",
              style: GoogleFonts.dmSans(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: 18,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(height: 2),
              Text(
                "$count en attente.",
                style: GoogleFonts.dmSans(
                  color: clrAdmin,
                  fontSize: 10,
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
          ],
        ),
        background: Padding(
          padding: const EdgeInsets.only(left: 24, top: 50),
          child: Text(
            "ADMINISTRATION",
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

  Widget _buildSectionHeader(String title, Color color) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
        child: Text(
          title,
          style: GoogleFonts.dmSans(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 11,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildUserList(List<dynamic> list) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final user = list[index];
         return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EmployeeDetailScreen(
                    userId: user['id'],
                    name: user['name'] ?? 'Inconnu',
                    email: user['email'] ?? '',
                  ),
                ),
              );
            },
            child: _buildEmployeeCard(
              user['id'],
              user['name'] ?? 'Inconnu',
              user['email'] ?? '',
              user['status'] ?? 'inactive',
            ),
          );
        },
        childCount: list.length,
        )
      ),
    );
  }

  bool _isProcessing = false;

 Widget _buildEmployeeCard(int userId, String name, String email, String status) {
  bool isActive = status == "active";
  
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: clrAdmin.withOpacity(0.05)),
    ),
    child: InkWell( // Utilise InkWell pour la carte pour un meilleur feedback visuel
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EmployeeDetailScreen(
              userId: userId,
              name: name,
              email: email,
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: clrAdmin.withOpacity(0.1),
              child: Text(name[0].toUpperCase(),
                  style: TextStyle(color: clrAdmin, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text(email, style: GoogleFonts.dmSans(color: clrT3, fontSize: 12)),
                ],
              ),
            ),
            
            // --- BOUTON D'ACTIVATION ---
            Material( // Ajout de Material pour isoler le clic du bouton
              color: Colors.transparent,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque, // Force la détection du clic sur toute la zone du bouton
                onTap: (isActive || _isProcessing) 
                    ? null 
                    : () {
                        debugPrint("Clic sur activation pour ID: $userId");
                        _handleActivate(userId);
                      },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFFEAF3DE) : const Color(0xFF639922),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _isProcessing && !isActive // Optionnel: loader sur le bouton
                      ? const SizedBox(
                          width: 15, 
                          height: 15, 
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                        )
                      : Text(
                          isActive ? "Actif" : "Valider", // Changé 'status' par un texte clair
                          style: GoogleFonts.dmSans(
                            color: isActive ? const Color(0xFF639922) : Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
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


  Future<void> _handleActivate(int userId) async {
    setState(() => _isProcessing = true);

    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');

    try {
      // Appel API
      final result = await _repo.activateUser(token!, userId);

      debugPrint("Activation réussie: $result");

      // Ton API renvoie déjà la structure {active: [], inactive: []}
      // On met donc à jour l'état local immédiatement
      setState(() {
        _users = {
          "active": List<dynamic>.from(result['active'] ?? []),
          "inactive": List<dynamic>.from(result['inactive'] ?? []),
        };
        _isProcessing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Utilisateur activé avec succès !"),
          backgroundColor: Color(0xFF639922),
        ),
      );
    } catch (e) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e"), backgroundColor: Colors.red),
      );
    }
  }
}
