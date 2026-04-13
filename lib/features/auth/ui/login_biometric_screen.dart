import 'package:checked/features/attendance/ui/admin_dashboard_screen.dart';
import 'package:checked/features/attendance/ui/dashboard_screen.dart';
import 'package:checked/features/auth/data/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginBiometricScreen extends StatefulWidget {
  const LoginBiometricScreen({super.key});

  @override
  State<LoginBiometricScreen> createState() => _LoginBiometricScreenState();
}

class _LoginBiometricScreenState extends State<LoginBiometricScreen>
    with TickerProviderStateMixin {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticating = false;

  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnim;
  late Animation<double> _fadeAnim;

  final Color clrBx = const Color(0xFF7B1B3B);
  final Color clrBx2 = const Color(0xFFC2325F);
  final Color clrT2 = const Color(0xFF6B535C);

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _pulseAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    _fadeController.forward();
    _authenticate();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

 Future<void> _authenticate() async {
  if (_isAuthenticating) return;
  try {
    setState(() => _isAuthenticating = true);

    // --- AJOUT : Vérification de la présence d'une sécurité sur le téléphone ---
    bool canCheck = await auth.canCheckBiometrics;
    bool isSupported = await auth.isDeviceSupported();
    List<BiometricType> availableBiometrics = await auth.getAvailableBiometrics();

    bool shouldAttemptAuth = canCheck && isSupported && availableBiometrics.isNotEmpty;
    bool authenticated = false;

    if (shouldAttemptAuth) {
      // Si une sécurité existe, on demande l'authentification
      authenticated = await auth.authenticate(
        localizedReason: 'Veuillez vous authentifier pour accéder à votre espace',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
          useErrorDialogs: true,
        ),
      );
    } else {
      // Si aucune sécurité n'est configurée, on considère l'étape comme "validée"
      debugPrint("Aucune sécurité configurée sur l'appareil. Passage direct.");
      authenticated = true; 
    }
    // -----------------------------------------------------------------------

    if (!mounted) return;

    if (!authenticated) {
      setState(() => _isAuthenticating = false);
      _showErrorDialog('Authentification échouée. Veuillez réessayer.');
      return;
    }

    // --- RESTE DU CODE (Refresh Token & Navigation) ---
    final prefs = await SharedPreferences.getInstance();
    final userEmail = prefs.getString('user_email');

    if (userEmail == null || userEmail.isEmpty) {
      _showErrorDialog('Email introuvable. Veuillez vous reconnecter.');
      return;
    }

    final authRepo = AuthRepository();
    final result = await authRepo.refreshToken(userEmail: userEmail);

    if (!mounted) return;

    if (result == null || result['success'] != true) {
      _showErrorDialog(result?['message']?.toString() ?? 'Erreur serveur');
      return;
    }

    final token = result['token'] ?? result['access_token'];
    if (token == null || token.toString().isEmpty) {
      _showErrorDialog('Token manquant');
      return;
    }

    await prefs.setString('auth_token', token.toString());

    final userMap = result['user'];
    final name = userMap?['name'] ?? 'Utilisateur';
    await prefs.setString('user_name', name);

    if (mounted) {
      // Utilisation du rôle pour diriger vers le bon Dashboard
      if (result['user']['role'] == 'admin') {
        Navigator.of(context, rootNavigator: true).pushReplacement(
          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
        );
      } else {
        Navigator.of(context, rootNavigator: true).pushReplacement(
          MaterialPageRoute(builder: (_) => DashboardScreen(userName: name)),
        );
      }
    }
  } catch (e) {
    debugPrint('Erreur lors de la procédure: $e');
    if (mounted) _showErrorDialog('Une erreur est survenue lors de la connexion.');
  } finally {
    if (mounted) setState(() => _isAuthenticating = false);
  }
}


  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Erreur',
          style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, color: clrBx),
        ),
        content: Text(message, style: GoogleFonts.dmSans(color: clrT2)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'OK',
              style: GoogleFonts.dmSans(
                  color: clrBx, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4F5),
      body: Stack(
        children: [
          // ── Décorations de fond ──
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: clrBx.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: clrBx2.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -40,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: clrBx.withOpacity(0.05),
              ),
            ),
          ),

          // ── Contenu principal ──
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 48),

                    // Badge "SÉCURISÉ"
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: clrBx.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: clrBx2,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "CONNEXION SÉCURISÉE",
                            style: GoogleFonts.dmSans(
                              color: clrBx,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    Text(
                      "Vérification\nd'identité",
                      style: GoogleFonts.dmSans(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1A0A0F),
                        height: 1.15,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "Posez votre doigt pour accéder\nà votre espace de travail.",
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        color: clrT2,
                        height: 1.5,
                      ),
                    ),

                    const Spacer(),

                    // ── Zone empreinte centrale ──
                    Center(
                      child: AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _isAuthenticating ? _pulseAnim.value : 1.0,
                            child: child,
                          );
                        },
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Halo externe
                            Container(
                              width: 180,
                              height: 180,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: clrBx.withOpacity(0.06),
                              ),
                            ),
                            // Halo intermédiaire
                            Container(
                              width: 148,
                              height: 148,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: clrBx.withOpacity(0.10),
                              ),
                            ),
                            // Cercle principal
                            Container(
                              width: 116,
                              height: 116,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [clrBx2, clrBx],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: clrBx.withOpacity(0.35),
                                    blurRadius: 30,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.fingerprint,
                                size: 56,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Statut
                    Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _isAuthenticating
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                key: const ValueKey('scanning'),
                                children: [
                                  SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: clrBx2,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    "Analyse en cours...",
                                    style: GoogleFonts.dmSans(
                                      color: clrT2,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                "Appuyez pour réessayer",
                                key: const ValueKey('idle'),
                                style: GoogleFonts.dmSans(
                                  color: clrT2,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                    ),

                    const Spacer(),

                    // ── Bouton réessayer ──
                    if (!_isAuthenticating)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _authenticate,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: clrBx,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            "Réessayer",
                            style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 16),

                    // ── Autre compte ──
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () =>
                            Navigator.pushReplacementNamed(context, '/register'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                                color: clrBx.withOpacity(0.2), width: 1.5),
                          ),
                        ),
                        child: Text(
                          "Utiliser un autre compte",
                          style: GoogleFonts.dmSans(
                            color: clrBx,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 36),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}