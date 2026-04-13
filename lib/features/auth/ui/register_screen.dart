import 'package:checked/features/auth/data/auth_repository.dart';
import 'package:checked/features/auth/ui/login_biometric_screen.dart';
import 'package:checked/features/auth/ui/verify_email_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool isDarkMode = false;

  final AuthRepository _authRepo = AuthRepository();
  bool _isLoading = false;

  // Couleurs de votre maquette
  final Color clrBx = const Color(0xFF7B1B3B); // Bordeaux
  final Color clrBx2 = const Color(0xFFC2325F); // Rose accent
  final Color clrT2 = const Color(0xFF6B535C); // Texte secondaire
  final Color clrT3 = const Color(0xFFA08C95); // Labels
  final Color clrGn3 = const Color(0xFFEAF3DE); // Fond succès (vert)
  final Color clrGn4 = const Color(0xFF173404); // Texte succès

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F6), // var(--neu)
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            // --- TOPBAR SIMULÉE ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "● Checked",
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w600,
                      color: clrBx,
                      fontSize: 18,
                    ),
                  ),

                  // Groupe Droite : Toggle Thème
                  IconButton(
                    onPressed: () {
                      // Logique de changement de thème ici
                      setState(() {
                        isDarkMode = !isDarkMode;
                      });
                    },
                    icon: Icon(
                      isDarkMode ? Icons.dark_mode : Icons.wb_sunny_outlined,
                      size: 20,
                      color: clrT2,
                    ),
                  ),
                ],
              ),
            ),

            // --- HERO SECTION ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: clrBx.withOpacity(0.08)),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "BIENVENUE",
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: clrBx2,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Créer mon compte",
                    style: GoogleFonts.dmSans(
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    "Pointage & présences",
                    style: GoogleFonts.dmSans(fontSize: 17, color: clrT2),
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

            // --- FORMULAIRE ---
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInputLabel("Nom complet"),
                      _buildCustomInput(_nameController, "Jean Dupont"),

                      const SizedBox(height: 20),

                      _buildInputLabel("Adresse email"),
                      _buildCustomInput(
                        _emailController,
                        "jean@entreprise.com",
                      ),

                      const SizedBox(height: 40),

                      // Hint box (Le petit encadré vert de la maquette)
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: clrGn3,
                          border: Border(
                            left: BorderSide(
                              color: const Color(0xFF639922),
                              width: 3,
                            ),
                          ),
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                          ),
                        ),
                        child: Text(
                          "Un code à 6 chiffres sera envoyé à cette adresse.",
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: clrGn4,
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),

                      // BOUTON PRINCIPAL
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: clrBx,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  "Créer mon compte",
                                  style: GoogleFonts.dmSans(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          "Votre compte sera activé par l'administrateur.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.dmSans(fontSize: 13, color: clrT3),
                        ),
                      ),

                      const SizedBox(height: 16),
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const LoginBiometricScreen(),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ), // Zone de clic plus large
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  color: clrT2,
                                ), // Texte gris standard
                                children: [
                                  const TextSpan(text: "Déjà un compte ? "),
                                  TextSpan(
                                    text: "Connexion.",
                                    style: GoogleFonts.dmSans(
                                      color:
                                          clrBx, // Ta couleur bordeaux/principale
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration
                                          .underline, // Optionnel : petit soulignement
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: clrT3,
        ),
      ),
    );
  }

  Widget _buildCustomInput(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: clrT3.withOpacity(0.5), fontSize: 16),
        filled: true,
        fillColor: const Color(0xFFFAF7F8),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: clrBx.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: clrBx2),
        ),
      ),
    );
  }

  Future<void> _handleRegister() async {
    debugPrint('[RegisterScreen] _handleRegister called');

    final String name = _nameController.text.trim();
    final String email = _emailController.text.trim();

    final RegExp nameRegex = RegExp(r"^[a-zA-ZÀ-ÿ\s']{3,}$");

    // 2. Validation de l'EMAIL (Format standard)
    final RegExp emailRegex = RegExp(
      r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$",
    );

    if (name.isEmpty || email.isEmpty) {

       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Veuillez remplir tous les champs"),
          backgroundColor: Colors.red,
        ),
      );

       
      return;
    }

    if (!nameRegex.hasMatch(name)) {

       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Veuillez entrer un nom valide (lettres uniquement, min. 3)"),
          backgroundColor: Colors.red,
        ),
      );
 
      return;
    }

    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Veuillez entrer une adresse email valide"),
          backgroundColor: Colors.red,
        ),
      );
       
      return;
    }

    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Veuillez remplir tous les champs"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await _authRepo.register(
      _nameController.text,
      _emailController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    debugPrint('[RegisterScreen] register result: $result');

    if (result['success']) {
      debugPrint("Inscription réussie, code envoyé à ${_emailController.text}");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Code envoyé !"),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VerifyEmailScreen(email: _emailController.text),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red, content: Text(result['message'])),
      );
    }
  }
}
