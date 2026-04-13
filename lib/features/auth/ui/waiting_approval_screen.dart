import 'package:checked/features/attendance/ui/admin_dashboard_screen.dart';
import 'package:checked/features/auth/data/auth_repository.dart';
import 'package:checked/features/attendance/ui/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WaitingApprovalScreen extends StatefulWidget {
  const WaitingApprovalScreen({super.key});

  @override
  State<WaitingApprovalScreen> createState() => _WaitingApprovalScreenState();
}

class _WaitingApprovalScreenState extends State<WaitingApprovalScreen> {
  bool _isChecking = false;

  final AuthRepository _authRepo = AuthRepository();

  @override
  void initState() {
    super.initState();
    // On lance la vérification automatique dès l'arrivée sur la page
    _checkStatus(isAutomatic: true);
  }

  @override
  Widget build(BuildContext context) {
    // Couleurs de la maquette
    const Color clrBx = Color(0xFF7B1B3B);
    const Color clrBx2 = Color(0xFFC2325F);
    const Color clrGn3 = Color(0xFFEAF3DE);
    const Color clrGn4 = Color(0xFF173404);
    const Color clrT2 = Color(0xFF6B535C);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F6),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "VÉRIFICATION",
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: clrBx2,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "En attente",
                    style: GoogleFonts.dmSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    "L'admin va activer votre compte",
                    style: GoogleFonts.dmSans(fontSize: 15, color: clrT2),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: 24,
                    height: 3,
                    decoration: BoxDecoration(
                      color: clrBx2,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),

            Divider(),

            // --- 3. CONTENU CENTRAL ---
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 30),
                    // Icône Sablier
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: clrBx.withOpacity(0.05),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.access_time_filled,
                        size: 64,
                        color: clrBx,
                      ),
                    ),

                    const SizedBox(height: 32),

                    Text(
                      "Email vérifié !",
                      style: GoogleFonts.dmSans(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: clrBx,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      "Votre inscription a été reçue. Un administrateur doit maintenant activer votre accès.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        color: clrT2,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Badge d'information (Vert)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: clrGn3,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF639922).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: clrGn4,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Vous recevrez une notification dès que votre accès sera activé.",
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                color: clrGn4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(), // Pousse le bouton vers le bas
                    // Bouton Actualiser
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        // La logique de vérification est liée ici
                        onPressed: _isChecking ? null : _checkStatus,

                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: clrBx),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),

                        // Le contenu du bouton change selon l'état _isChecking
                        child: _isChecking
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    clrBx,
                                  ),
                                ),
                              )
                            : Text(
                                "Actualiser mon statut",
                                style: GoogleFonts.dmSans(
                                  color: clrBx,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _checkStatus({bool isAutomatic = false}) async {
    setState(() => _isChecking = true);

    // 1. Récupérer le token depuis le stockage local
    String? token;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
    } catch (e) {
      debugPrint('[WaitingApprovalScreen] SharedPreferences error: $e');
      if (!mounted) return;
      setState(() => _isChecking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text('Impossible d\'accéder au stockage local.'),
        ),
      );
      return;
    }

    if (token == null || token.isEmpty) {
      debugPrint('[WaitingApprovalScreen] auth_token missing in localstorage');
      if (!mounted) return;
      setState(() => _isChecking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text('Token manquant. Veuillez vous reconnecter.'),
        ),
      );
      return;
    }

    debugPrint(
      '[WaitingApprovalScreen] auth_token loaded from localstorage: $token',
    );
    final result = await _authRepo.getUserInfo(token);

    setState(() => _isChecking = false);
    debugPrint('[WaitingApprovalScreen] getUserInfo result: $result');
    final prefs = await SharedPreferences.getInstance();
    String userName = prefs.getString('user_name') ?? "Utilisateur";

    if (result['success']) {
      final user = result['user'];

      // On vérifie si l'admin a rempli 'email_verified_at' (ou un champ 'is_active')
      // Dans votre Laravel, verified.employee vérifie probablement ce statut
      if (user['status'] == 'active') {
        // SUCCÈS : Le compte est activé
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Compte activé ! Bienvenue."),
            backgroundColor: Colors.green,
          ),
        );

        // On vérifie si le rôle est admin (à adapter selon votre clé API, ex: user['role'])
        if (user['role'] == 'admin') {
          // Redirection vers votre page Admin
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const AdminDashboardScreen(),
            ), // Assurez-vous d'importer cette page
          );
        } else {
          // Redirection standard vers le Dashboard utilisateur
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DashboardScreen(userName: userName),
            ),
          );
        }

       
      } else {
        // TOUJOURS EN ATTENTE
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Votre compte est toujours en attente de validation.",
            ),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message']), backgroundColor: Colors.red),
      );
    }
  }
}
