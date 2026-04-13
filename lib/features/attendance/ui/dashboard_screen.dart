import 'package:checked/features/attendance/data/attendance_repository.dart';
import 'package:checked/features/attendance/ui/attendance_history_screen.dart';
import 'package:checked/features/auth/ui/login_biometric_screen.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.userName});

  final String userName;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

// Ajoutez cette petite fonction utilitaire en bas de votre fichier ou dans un fichier utils
extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${this.substring(1).toLowerCase()}";
  }
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Couleurs de la maquette
  final Color clrBx = const Color(0xFF7B1B3B);
  final Color clrBx2 = const Color(0xFFC2325F);
  final Color clrT2 = const Color(0xFF6B535C);

  final Color clrT3 = const Color(0xFFA08C95); // Labels
  final Color clrGn3 = const Color(0xFFEAF3DE); // Fond succès (vert)
  final Color clrGn4 = const Color(0xFF173404); // Texte succès

  String arrivalDate = "--:--"; // Valeur par défaut (le tiret)
  String departureDate = "--:--"; // Valeur par défaut
  bool _isProcessingScan = false;
  bool allowDuplicates = true;

  final MobileScannerController controller = MobileScannerController();

  @override
  void initState() {
    super.initState();
    // Appelle la méthode async sans await, sans rendre initState async
    _loadTodayAttendance();
  }

  Future<void> _loadTodayAttendance() async {
    final AttendanceRepository _attendanceRepo = AttendanceRepository();

    final prefs = await SharedPreferences.getInstance();
    final String? authToken = prefs.getString('auth_token');
    if (authToken == null || authToken.isEmpty) return;

    try {
      final result = await _attendanceRepo.getTodayAttendance(
        authToken: authToken,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>? ?? {};
        setState(() {
          arrivalDate = _formatTime(data['check_in']);
          departureDate = _formatTime(data['check_out']);
        });
      } else {
        setState(() {
          arrivalDate = '--:--';
          departureDate = '--:--';
        });
      }
    } catch (e) {
      debugPrint("Erreur lors du chargement initial : $e");
    }
  }

  String _formatTime(dynamic time) {
    if (time == null || time.toString().isEmpty) return '--:--';
    String t = time.toString();
    if (t.contains(' '))
      return t.split(' ')[1].substring(0, 5); // Récupère HH:mm
    return t;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F6),
      body: SafeArea(
        // Le RefreshIndicator doit envelopper le scroll
        child: RefreshIndicator(
          onRefresh: _loadTodayAttendance,
          color: clrBx,
          backgroundColor: Colors.white,
          child: CustomScrollView(
            // AlwaysScrollableScrollPhysics est CRUCIAL ici
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // 1. Le Header (On utilise un SliverToBoxAdapter pour transformer un widget classique en sliver)
              SliverToBoxAdapter(child: _buildHeader()),

              // 2. Le contenu principal
              SliverFillRemaining(
                hasScrollBody:
                    false, // Permet d'utiliser Spacer() ou de centrer du contenu
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      Text(
                        DateFormat(
                          'EEEE, dd MMMM yyyy',
                          'fr_FR',
                        ).format(DateTime.now()).capitalize(),
                        style: GoogleFonts.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: clrBx,
                        ),
                      ),
                      Text(
                        "Prêt pour le pointage ?",
                        style: GoogleFonts.dmSans(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: clrBx,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Scannez le QR Code de la borne pour enregistrer votre présence.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.dmSans(fontSize: 14, color: clrT2),
                      ),
                      const SizedBox(height: 40),

                      // BOUTON DE SCAN
                      GestureDetector(
                        onTap: _openScanner,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: clrBx.withOpacity(0.1),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [clrBx, clrBx2],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.qr_code_scanner,
                                size: 70,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        "Appuyez pour scanner",
                        style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600,
                          color: clrBx2,
                        ),
                      ),

                      // Remplace le Spacer() pour pousser les stats vers le bas
                      const Expanded(child: SizedBox(height: 40)),

                      Text(
                        "Aujourd'hui",
                        style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600,
                          color: clrBx2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildAttendanceStatus(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: clrBx.withOpacity(0.1),
            radius: 25,
            child: Icon(Icons.person, color: clrBx),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Bonjour,",
                style: GoogleFonts.dmSans(color: clrT2, fontSize: 14),
              ),
              Text(
                // recuperer le nom de l'utilisateur depuis SharedPreferences
                widget.userName,
                style: GoogleFonts.dmSans(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              // rediriger vers historique
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AttendanceHistoryScreen(),
                ),
              );
            },
            icon: const Icon(Icons.history, color: Colors.redAccent),
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceStatus() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        children: [
          // --- BLOC ARRIVÉE ---
          Expanded(
            child: _buildInfoCard(
              title: "Arrivée",
              time:
                  arrivalDate, // À remplacer par votre variable (ex: attendance['check_in'] ?? '--:--')
              icon: Icons.login_rounded,
              color: arrivalDate == "--:--" ? clrT3 : const Color(0xFF639922),
            ),
          ),
          const SizedBox(width: 16),
          // --- BLOC DÉPART ---
          Expanded(
            child: _buildInfoCard(
              title: "Départ",
              time:
                  departureDate, // À remplacer par votre variable (ex: attendance['check_out'] ?? '--:--')
              icon: Icons.logout_rounded,
              color: departureDate == "--:--" ? clrT3 : clrBx2,
            ),
          ),
        ],
      ),
    );
  }

  // Widget utilitaire pour créer les cartes d'info
  Widget _buildInfoCard({
    required String title,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: clrBx.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: clrT2,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            time,
            style: GoogleFonts.dmSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: time == "--:--" ? Colors.red : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // --- LOGIQUE DE SCAN ---
  void _openScanner() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: MobileScanner(
          controller: controller,
          onDetect: (capture) {
            if (_isProcessingScan) return;

            final List<Barcode> barcodes = capture.barcodes;
            for (final barcode in barcodes) {
              final rawValue = barcode.rawValue;
              if (rawValue == null || rawValue.isEmpty) continue;

              _isProcessingScan = true;
              debugPrint('QR Code détecté: $rawValue');
              Navigator.pop(context); // Ferme le scanner
              _handleScanResult(rawValue);
              break;
            }
          },
        ),
      ),
    );
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('auth_token');

    if (mounted)
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginBiometricScreen()),
        (route) => false,
      );
  }

  void _handleScanResult(String qrCodeToken) async {
    final AttendanceRepository _authRepo = AttendanceRepository();

    // 0. Normaliser le code scanné
    final String normalizedToken = _normalizeQrValue(qrCodeToken);
    if (normalizedToken.isEmpty) {
      _isProcessingScan = false;
      _showErrorDialog('QR Code invalide. Veuillez réessayer.');
      return;
    }

    // 1. Afficher un indicateur de chargement
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // 1. Vérifier si le service GPS est activé
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) Navigator.pop(context);
        _showErrorDialog("Le service de localisation est désactivé.");
        return;
      }

      // 2. Vérifier les permissions et récupérer la position GPS
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) Navigator.pop(context);
          _showErrorDialog("Permissions GPS refusées.");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) Navigator.pop(context);
        _showErrorDialog(
          "Les permissions sont bloquées. Activez-les dans les paramètres.",
        );
        return;
      }

      // Position? lastKnown = await Geolocator.getLastKnownPosition();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      Position position =
          await Geolocator.getCurrentPosition(
            desiredAccuracy:
                LocationAccuracy.medium, // Suffit largement pour 200-500m
            timeLimit: const Duration(seconds: 5), // 👈 Timeout de sécurité
          ).catchError((_) async {
            // Si timeout, on prend la dernière position connue
            return await Geolocator.getLastKnownPosition() ??
                Position(
                  latitude: 0,
                  longitude: 0,
                  timestamp: DateTime.now(),
                  accuracy: 0,
                  altitude: 0,
                  heading: 0,
                  speed: 0,
                  speedAccuracy: 0,
                  altitudeAccuracy: 0,
                  headingAccuracy: 0,
                );
          });

      // 3. Récupérer le token d'authentification sauvegardé
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = prefs.getString('auth_token');

      // Dans _handleScanResult, juste avant l'appel API (étape 4)
      debugPrint('--- ENVOI AU SERVEUR ---');
      debugPrint('URL Token: $normalizedToken');
      debugPrint('Lat/Lng: ${position.latitude}, ${position.longitude}');
      debugPrint('Auth Token: ${authToken?.substring(0, 10)}...');

      // 4. Envoyer à Laravel
      final result = await _authRepo.sendScanData(
        qrToken: normalizedToken,
        lat: position.latitude,
        lng: position.longitude,
        authToken: authToken!,
      );

      debugPrint('--- RÉPONSE SERVEUR ---');
      debugPrint(result.toString());

      Navigator.pop(context); // Fermer le loader

      if (!mounted) return;

      // 5. Gérer la réponse
      if (result['attendance'] != null) {
        final int attendanceId =
            result['attendance']['id']; // On récupère l'ID (ex: 27)
        setState(() {
          // Mettre à jour vos blocs Arrivée/Départ avec result['time']
          if (result['type'] == 'check_in') {
            arrivalDate = result['time'];
          } else {
            departureDate = result['time'];
          }
        });

        _showSuccessAttendance(
          attendanceId: attendanceId,
          type: result['type'],
          time: result['time'],
          distance: (result['distance'] ?? '0').toString(),
          status: result['attendance']['status'] ?? 'present',
        );
      } else {
        _showErrorDialog(_formatMessage(result['message']?.toString()));
      }
    } catch (e) {
      Navigator.pop(context);
      debugPrint("ERREUR GPS PRECISE: $e");
      _showErrorDialog("Erreur : Vérifiez votre GPS et votre connexion.");
    } finally {
      _isProcessingScan = false;
    }
  }

  void _showSuccessAttendance({
    required int attendanceId,
    required String type,
    required String time,
    required String distance,
    required String status,
  }) {
    // Controller pour récupérer le texte saisi
    final TextEditingController motifController = TextEditingController();
    bool isUpdating = false; // Pour gérer l'état du bouton

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        // Utilisation de StatefulBuilder pour animer le bouton localement
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
          ),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ), // Évite que le clavier cache le bouton
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // --- ICÔNE ET TITRE ---
                  Icon(
                    Icons.check_circle_rounded,
                    size: 80,
                    color: const Color(0xFF639922),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    type == 'check_in'
                        ? "Arrivée enregistrée"
                        : "Départ enregistré",
                    style: GoogleFonts.dmSans(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // --- DÉTAILS ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Column(
                      children: [
                        _buildPopupDetail(
                          Icons.access_time_rounded,
                          "Heure",
                          time,
                        ),
                        _buildPopupDetail(
                          Icons.assignment_ind_rounded,
                          "Statut",
                          status == 'late' ? 'En retard' : 'Présent',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // --- CHAMP MOTIF (DESIGN MODERNE) ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          type == 'check_in'
                              ? "Motif de l'arrivée (Optionnel)"
                              : "Motif du départ (Optionnel)",
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: clrT2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: motifController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText: "Ex: Travail sur le projet Checked...",
                            hintStyle: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF8F5F6),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide(
                                color: clrBx2.withOpacity(0.3),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),

                  // --- BOUTON DE VALIDATION ET MISE À JOUR ---
                  Padding(
                    padding: const EdgeInsets.all(30),
                    child: SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: isUpdating
                            ? null
                            : () async {
                                setModalState(() => isUpdating = true);

                                // Logique d'appel vers Laravel
                                await _submitMotif(
                                  attendanceId,
                                  type,
                                  motifController.text,
                                );

                                if (mounted) Navigator.pop(context);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF639922),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        child: isUpdating
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                "Terminer & Enregistrer",
                                style: GoogleFonts.dmSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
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
      ),
    );
  }

  Future<void> _submitMotif(int id, String type, String motif) async {
    if (motif.isEmpty) return; // Pas besoin d'appeler l'API si c'est vide

    final AttendanceRepository repo = AttendanceRepository();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');

    try {
      // On prépare le body selon le type de pointage
      final Map<String, String> body = {};
      if (type == 'check_in') {
        body['motif_arrivee'] = motif;
      } else {
        body['motif_depart'] = motif;
      }

      // Appel à votre route update-motif
      // Note : Vous devrez ajouter cette méthode 'updateMotifs' dans votre AttendanceRepository
      var result = await repo.updateMotif(attendanceId: id, authToken: token!, motifs: body);

      debugPrint("Motif mis à jour avec succès: ");
    } catch (e) {
      debugPrint("Erreur lors de l'envoi du motif : $e");
      _showErrorDialog("Le motif n'a pas pu être sauvegardé.");
    }
  }

  // Widget utilitaire pour les lignes de détails dans la popup
  Widget _buildPopupDetail(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF6B535C), size: 24),
          const SizedBox(width: 15),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 16,
              color: const Color(0xFF6B535C),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  String _normalizeQrValue(String rawValue) {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) return '';

    // Si le QR code est une URL, on essaie d'extraire le paramètre 'token'
    // MAIS si votre backend attend l'URL entière comme token, il faut retourner 'trimmed'
    if (trimmed.contains('?token=')) {
      try {
        final uri = Uri.parse(trimmed);
        return uri.queryParameters['token'] ?? trimmed;
      } catch (_) {
        return trimmed;
      }
    }
    return trimmed; // Retourne la valeur brute du QR (recommandé pour votre code Laravel)
  }

  String _formatMessage(String? message) {
    if (message == null || message.isEmpty) {
      return 'Action effectuée.';
    }

    final trimmed = message.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return 'QR Code scanné. Veuillez réessayer si nécessaire.';
    }

    return trimmed;
  }

  void _showErrorDialog(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }
}
