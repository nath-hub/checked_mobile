import 'package:checked/features/auth/data/auth_repository.dart';
import 'package:checked/features/auth/ui/waiting_approval_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String email; // On passe l'email depuis la page d'inscription

  const VerifyEmailScreen({super.key, required this.email});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;

  // Couleurs de votre maquette
  final Color clrBx = const Color(0xFF7B1B3B);
  final Color clrBx2 = const Color(0xFFC2325F);
  final Color clrT2 = const Color(0xFF6B535C);
  final Color clrT3 = const Color(0xFFA08C95);

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onOtpDigitChange(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F6),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios, size: 18),
              ),
              const SizedBox(height: 20),
              Text(
                "VÉRIFICATION",
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: clrBx2,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Saisir le code",
                style: GoogleFonts.dmSans(
                  fontSize: 29,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Nous avons envoyé un code à 6 chiffres sur ${widget.email}",
                style: GoogleFonts.dmSans(fontSize: 15, color: clrT2),
              ),
              const SizedBox(height: 40),

              // --- GRILLE DES 6 CHIFFRES ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) => _buildOtpBox(index)),
              ),

              const SizedBox(height: 40),

              // BOUTON VALIDER
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _verifyCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: clrBx,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          "Vérifier le compte",
                          style: GoogleFonts.dmSans(color: Colors.white),
                        ),
                ),
              ),

              const SizedBox(height: 20),
              Center(
                child: TextButton(
                  onPressed: () {
                    /* TODO: Renvoyer le code */
                  },
                  child: Text(
                    "Renvoyer le code",
                    style: GoogleFonts.dmSans(
                      color: clrBx2,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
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

  Widget _buildOtpBox(int index) {
    return SizedBox(
      width: 55,
      height: 55,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          counterText: "",
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: clrBx.withOpacity(0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: clrBx2, width: 2),
          ),
        ),
        onChanged: (value) => _onOtpDigitChange(index, value),
      ),
    );
  }

  Future<void> _verifyCode() async {
    // 1. Récupérer le code complet
    String fullCode = _controllers.map((c) => c.text).join();
    final AuthRepository _authRepo = AuthRepository();

    if (fullCode.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez saisir les 6 chiffres")),
      );
      return;
    }

    setState(() => _isLoading = true);

    // 2. Appel au Repository
    // Note: On utilise widget.email qui a été passé depuis la page d'inscription
    final result = await _authRepo.verifyEmail(widget.email, fullCode);

    setState(() => _isLoading = false);

    if (result['success']) {
      // --- SUCCÈS ---
      // C'est ici qu'on récupère le token renvoyé par Laravel
      final dynamic tokenValue = result['token'];
      final String token = tokenValue?.toString() ?? '';
      final dynamic email = result['user']['email'];
      final dynamic name = result['user']['name'];
      debugPrint('[VerifyEmailScreen] token from API: $tokenValue');

      if (token.isEmpty) {
        debugPrint('[VerifyEmailScreen] token missing in API response');
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text('Token non reçu. Veuillez réessayer.'),
          ),
        );
        return;
      }

      try {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await prefs.setString('user_email', email);
        await prefs.setString('user_name', name);
      } catch (e) {
        debugPrint('[VerifyEmailScreen] SharedPreferences error: $e');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text('Impossible de sauvegarder le token localement.'),
          ),
        );
        setState(() => _isLoading = false);
        return;
      }

      debugPrint('Token reçu : $token');

      // Navigation vers la page d'attente
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const WaitingApprovalScreen()),
        (route) =>
            false, // On vide la pile de navigation pour ne pas revenir en arrière
      );
    } else {
      // --- ERREURS (422, 410, 404) ---
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text(result['message'] ?? "Erreur de validation"),
        ),
      );

      // Si le code est expiré (Status 410), on pourrait vider les champs
      if (result['expired'] == true) {
        for (var controller in _controllers) {
          controller.clear();
        }
        _focusNodes[0].requestFocus();
      }
    }
  }
}
