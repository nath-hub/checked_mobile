import 'dart:io';

import 'package:checked/features/attendance/data/attendance_repository.dart';
import 'package:checked/features/attendance/ui/employee_detail_screen.dart';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// ... imports identiques ...

class DailyAttendanceScreen extends StatefulWidget {
  const DailyAttendanceScreen({super.key});

  @override
  State<DailyAttendanceScreen> createState() => _DailyAttendanceScreenState();
}

class _DailyAttendanceScreenState extends State<DailyAttendanceScreen> {
  final AttendanceRepository _repo = AttendanceRepository();
  List<dynamic> _records = [];
  bool _isLoading = true;
  DateTime _selectedDate = DateTime.now();

  final Color clrAdmin = const Color(0xFF7B1B3B);
  final Color clrT3 = const Color(0xFFA08C95);

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token') ?? '';
      String dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

      // Appel au endpoint /admin/attendance-records
      final result = await _repo.getAllHistory(authToken: token, date: dateStr);
      setState(() {
        _records = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Calcul dynamique pour le sous-titre
    int presentCount = _records.where((r) => r['check_in'] != null).length;
    String formattedDate = DateFormat(
      'EEEE d MMMM',
      'fr_FR',
    ).format(DateTime.now());
    formattedDate = formattedDate[0].toUpperCase() + formattedDate.substring(1);

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBFC),
      body: Stack(
        // Utilisation d'un Stack pour superposer le bouton en bas
        children: [
          _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF7B1B3B)),
                )
              : CustomScrollView(
                  slivers: [
                    _buildAppBar(presentCount, _records.length),
                    _buildPresenceList(),
                    // Padding pour que le dernier élément ne soit pas caché par le bouton
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),

          // --- BOUTON EXPORTER LE RAPPORT ---
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: _buildExportButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(int present, int total) {
    String formattedSelectedDate = DateFormat(
      'EEEE d MMMM',
      'fr_FR',
    ).format(_selectedDate);
    formattedSelectedDate =
        formattedSelectedDate[0].toUpperCase() +
        formattedSelectedDate.substring(1);

    final bool isToday = DateUtils.isSameDay(_selectedDate, DateTime.now());

    return SliverAppBar(
      expandedHeight: 200.0,
      pinned: true,
      elevation: 0,
      backgroundColor: const Color(0xFFFDFBFC),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Padding(
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Label discret
              Text(
                "JOURNÉE DU",
                style: GoogleFonts.dmSans(
                  color: clrAdmin.withOpacity(0.5),
                  fontWeight: FontWeight.w900,
                  fontSize: 9,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),

              // 👇 SÉLECTEUR DE DATE — pill cliquable
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isToday ? clrAdmin.withOpacity(0.07) : clrAdmin,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 14,
                        color: isToday ? clrAdmin : Colors.white,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isToday
                            ? "Aujourd'hui · ${DateFormat('dd/MM/yyyy').format(_selectedDate)}"
                            : formattedSelectedDate,
                        style: GoogleFonts.dmSans(
                          color: isToday ? clrAdmin : Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.expand_more_rounded,
                        size: 16,
                        color: isToday ? clrAdmin : Colors.white,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Titre
              Text(
                "Historique des présences",
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 4),
              // Sous-titre stats
              Row(
                children: [
                  _statPill(
                    "$present présents",
                    const Color(0xFFEAF3DE),
                    const Color(0xFF009B40),
                  ),
                  const SizedBox(width: 8),
                  _statPill(
                    "${total - present} absents",
                    Colors.red.shade50,
                    Colors.red.shade400,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Petite pill de stat
  Widget _statPill(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // Méthode séparée pour le DatePicker
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: clrAdmin,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _fetchData();
    }
  }

  String _formatT(dynamic t) {
    if (t == null) return "--:--";
    String s = t.toString();
    if (s.contains('T'))
      return DateFormat('HH:mm').format(DateTime.parse(s).toLocal());
    if (s.contains(':')) return s.substring(0, 5);
    return "--:--";
  }

  Widget _buildPresenceList() {
    if (_records.isEmpty && !_isLoading) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.event_busy_rounded,
                size: 64,
                color: clrAdmin.withOpacity(0.2),
              ),
              const SizedBox(height: 16),
              Text(
                "Aucun enregistrement pour cette date",
                style: GoogleFonts.dmSans(color: clrT3),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final record = _records[index];
          // Accès sécurisé au nom grâce au with('user') de Laravel
          final int userId = record['user_id'] ?? 0;
          final String userName = record['user']?['name'] ?? "Inconnu";
          final String checkIn = _formatT(record['check_in']);
          final String checkOut = _formatT(record['check_out']);

          final String status = record['status'] ?? 'present';
          final String email = record['user']?['email'] ?? "email inconnu";

          return _buildPresenceCard(
            userId,
            userName,
            checkIn,
            checkOut,
            status,
            email,
          );
        }, childCount: _records.length),
      ),
    );
  }

  Widget _buildExportButton() {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        color: clrAdmin,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: clrAdmin.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            showModalBottomSheet(
              context: context,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              builder: (context) => Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Exporter le rapport",
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ListTile(
                      leading: const Icon(
                        Icons.picture_as_pdf,
                        color: Colors.red,
                      ),
                      title: const Text("Format PDF (Imprimable)"),
                      onTap: () {
                        Navigator.pop(context);
                        _exportToPDF();
                      },
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.table_rows,
                        color: Colors.green,
                      ),
                      title: const Text("Format Excel / CSV (Gestion)"),
                      onTap: () {
                        Navigator.pop(context);
                        _exportToCSV();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Text(
              "Exporter le rapport",
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _exportToCSV() async {
    // 1. Fonctions utilitaires de formatage (Identiques au PDF)
    String formatTime(dynamic value) {
      if (value == null || value.toString().isEmpty) return "--:--";
      try {
        // Conversion en DateTime puis en heure locale du Cameroun
        DateTime dateTime = DateTime.parse(value.toString()).toLocal();
        return DateFormat('HH:mm').format(dateTime);
      } catch (e) {
        return value.toString().length >= 5
            ? value.toString().substring(0, 5)
            : "--:--";
      }
    }

    String formatStatus(dynamic status) {
      switch (status.toString().toLowerCase()) {
        case 'late':
          return "Retard";
        case 'absent':
          return "Absent";
        case 'present':
          return "Présent";
        default:
          return "Présent";
      }
    }

    // 2. Préparation des données
    List<List<dynamic>> rows = [];

    // En-têtes (On peut ajouter des infos comme l'ID pour plus de précision)
    rows.add([
      "Nom de l'employé",
      "Email",
      "Date",
      "Heure Arrivée",
      "Motif Arrivée",
      "Heure Départ",
      "Motif Départ",
      "Statut",
    ]);

    for (var record in _records) {
      List<dynamic> row = [];
      row.add(record['user']?['name'] ?? "Inconnu");
      row.add(record['user']?['email'] ?? "N/A");
      row.add(record['date'] ?? "");
      row.add(formatTime(record['check_in']));
      row.add(record['motif_arrivee'] ?? ""); // Récupération du motif
      row.add(formatTime(record['check_out']));
      row.add(record['motif_depart'] ?? ""); // Récupération du motif
      row.add(formatStatus(record['status']));
      rows.add(row);
    }

    try {
      // 3. Conversion et Création du fichier
      // On force le délimiteur point-virgule (;) souvent préféré par Excel en Afrique/Europe
      String csvData = const ListToCsvConverter(
        fieldDelimiter: ';',
      ).convert(rows);

      final directory =
          await getApplicationDocumentsDirectory(); // Plus stable que Temporary
      final String fileName =
          "Rapport_Checked_${DateFormat('dd_MM_yyyy').format(DateTime.now())}.csv";
      final path = "${directory.path}/$fileName";

      final file = File(path);
      await file.writeAsString(csvData);

      // 4. Partage
      await Share.shareXFiles(
        [XFile(path)],
        text:
            'Veuillez trouver ci-joint le rapport de présences Checked du ${DateTime.now().day}/${DateTime.now().month}.',
        subject: 'Rapport de présences Checked',
      );
    } catch (e) {
      debugPrint("Erreur lors de l'export CSV: $e");
    }
  }

  Future<void> _exportToPDF() async {
    final pdf = pw.Document();
    final primaryColor = PdfColor.fromInt(0xFF7B1B3B); // Ton bordeaux Checked
    final greyColor = PdfColors.grey700;

    // --- Fonctions utilitaires ---
    String formatTime(dynamic value) {
      if (value == null || value.toString().isEmpty) return "--:--";
      try {
        DateTime dateTime = DateTime.parse(value.toString()).toLocal();
        return DateFormat('HH:mm').format(dateTime);
      } catch (e) {
        return value.toString().length >= 5
            ? value.toString().substring(0, 5)
            : "--:--";
      }
    }

    String formatStatus(dynamic status) {
      switch (status.toString().toLowerCase()) {
        case 'late':
          return "Retard";
        case 'absent':
          return "Absent";
        case 'present':
          return "Présent";
        default:
          return "Présent";
      }
    }

    // Couleur du texte selon le statut
    PdfColor getStatusColor(dynamic status) {
      switch (status.toString().toLowerCase()) {
        case 'late':
          return PdfColors.red700;
        case 'absent':
          return PdfColors.orange700;
        default:
          return PdfColors.green700;
      }
    }

    pdf.addPage(
      pw.MultiPage(
        // MultiPage pour gérer les longs tableaux sur plusieurs feuilles
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // --- HEADER PROFESSIONNEL ---
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      "CHECKED",
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    pw.Text(
                      "Système de Pointage Numérique",
                      style: const pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      "Rapport de Présences",
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      "Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}",
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),

            pw.SizedBox(height: 20),
            pw.Divider(color: primaryColor, thickness: 1.5),
            pw.SizedBox(height: 20),

            // --- TABLEAU STYLISÉ ---
           pw.TableHelper.fromTextArray(
            context: context,
            border: null,
            headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 9),
            headerDecoration: pw.BoxDecoration(color: primaryColor),
            cellHeight: 25,
            columnWidths: {
              0: const pw.FlexColumnWidth(3), // Nom
              1: const pw.FlexColumnWidth(2), // Arrivée
              2: const pw.FlexColumnWidth(3), // Motif Arrivée
              3: const pw.FlexColumnWidth(2), // Départ
              4: const pw.FlexColumnWidth(3), // Motif Départ
              5: const pw.FlexColumnWidth(2), // Statut
            },
              data: <List<dynamic>>[
                [
                  'Employé',
                  'Arrivée',
                  'Motif (Arr.)',
                  'Départ',
                  'Motif (Dép.)',
                  'Statut',
                ],
                ..._records.map((record) {
                  final status = record['status'];
                  return [
                    record['user']?['name'] ?? "Inconnu",
                    formatTime(record['check_in']),
                    record['motif_arrivee'] ?? "-", // Nouveau
                    formatTime(record['check_out']),
                    record['motif_depart'] ?? "-", // Nouveau
                    pw.Text(
                      formatStatus(status),
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        color: getStatusColor(status),
                        fontSize: 8,
                      ),
                    ),
                  ];
                }),
              ],
            ),

            // --- FOOTER ---
            pw.SizedBox(height: 40),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                "Nombre total d'enregistrements : ${_records.length}",
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ];
        },
        footer: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(top: 20),
            child: pw.Text(
              'Page ${context.pageNumber} sur ${context.pagesCount}',
              style: const pw.TextStyle(color: PdfColors.grey, fontSize: 9),
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Rapport_Checked_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  Widget _buildPresenceCard(
    int userId,
    String name,
    String checkIn,
    String checkOut,
    String status,
    String email,
  ) {
    final Map<String, dynamic> statusConfig =
        {
          'present': {
            'label': 'Présent',
            'bgColor': const Color(0xFFEAF3DE),
            'textColor': const Color.fromARGB(255, 0, 155, 64),
          },
          'late': {
            'label': 'Retard',
            'bgColor': const Color.fromARGB(255, 255, 242, 228),
            'textColor': const Color.fromARGB(255, 241, 138, 2),
          },
          'absent': {
            'label': 'Absent',
            'bgColor': Colors.red.shade50,
            'textColor': Colors.red.shade700,
          },
        }[status.toLowerCase()] ??
        {
          'label': status,
          'bgColor': Colors.grey.shade100,
          'textColor': Colors.grey.shade600,
        };

    bool isAbsent = status.toLowerCase() == 'absent';

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                EmployeeDetailScreen(userId: userId, name: name, email: email),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: clrAdmin.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 22,
              backgroundColor: clrAdmin.withOpacity(0.1),
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : "?",
                style: TextStyle(color: clrAdmin, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 15),

            // Infos Employé et Horaires
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (isAbsent)
                    Text(
                      "Aucune activité enregistrée",
                      style: GoogleFonts.dmSans(
                        color: Colors.red.shade300,
                        fontSize: 11,
                      ),
                    )
                  else
                    Row(
                      children: [
                        // Arrivée
                        Icon(
                          Icons.login_rounded,
                          size: 12,
                          color: Colors.green.shade300,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          checkIn,
                          style: GoogleFonts.dmSans(
                            color: clrT3,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Départ
                        Icon(
                          Icons.logout_rounded,
                          size: 12,
                          color: Colors.red.shade300,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          checkOut == "--:--" ? "En cours" : checkOut,
                          style: GoogleFonts.dmSans(
                            color: checkOut == "--:--"
                                ? clrAdmin.withOpacity(0.5)
                                : clrT3,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // Badge de Statut
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: statusConfig['bgColor'],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                statusConfig['label'],
                style: GoogleFonts.dmSans(
                  color: statusConfig['textColor'],
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
