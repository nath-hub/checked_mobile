import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';

class QRCodeScreen extends StatefulWidget {
  const QRCodeScreen({super.key});

  @override
  State<QRCodeScreen> createState() => _QRCodeScreenState();
}

class _QRCodeScreenState extends State<QRCodeScreen> {
  final Color clrAdmin = const Color(0xFF7B1B3B); // Ton bordeaux
  final Color clrBg = const Color(0xFFFDFBFC);

  @override
  Widget build(BuildContext context) {
    String _qrTimestamp = DateTime.now().millisecondsSinceEpoch.toString();
    return Scaffold(
      backgroundColor: clrBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            // --- HEADER ---
            Text(
              "QR code du jour",
              style: GoogleFonts.dmSans(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildBadge("Pointage bureau", clrAdmin),
                const SizedBox(width: 8),
                _buildBadge("GPS activé", Colors.green),
              ],
            ),

            const SizedBox(height: 32),

            // --- QR CODE BOX ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: clrAdmin.withOpacity(0.08),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Utilisation de SvgPicture pour ton API Laravel
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SvgPicture.network(
                      "https://www.checked.zeta-app.fr/public/api/attendance/qr?t=$_qrTimestamp", // Ton endpoint PHP
                      width: 220,
                      height: 220,

                      key: ValueKey(DateTime.now().toString()),
                      placeholderBuilder: (context) => const SizedBox(
                        width: 220,
                        height: 220,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            Text(
              "Affiché sur le murs au bureau",
              style: GoogleFonts.dmSans(color: Colors.grey, fontSize: 13),
            ),

            const SizedBox(height: 40),

            // --- STATS GRID ---
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                _buildStatCard("Rayon GPS", "200 m", Icons.track_changes),
                _buildStatCard("Type", "Renouvelable", Icons.cached),
              ],
            ),

            const SizedBox(height: 40),

            // --- ACTION BUTTON ---
            // --- DANS TON WIDGET BUILD ---
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Row(
                children: [
                  // Bouton Régénérer (Principal)
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: () => setState(() {
                          _qrTimestamp = DateTime.now().millisecondsSinceEpoch
                              .toString();
                        }),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text("Régénérer"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: clrAdmin,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Bouton Imprimer/PDF (Secondaire)
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      height: 55,
                      child: OutlinedButton(
                        onPressed: () => _generatePdfAndPrint(
                          "https://www.checked.zeta-app.fr/public/api/attendance/scan?token=XYZ",
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: clrAdmin),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Icon(
                          Icons.picture_as_pdf_rounded,
                          color: clrAdmin,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _generatePdfAndPrint(String qrUrl) async {
    final pdf = pw.Document();

    // On récupère l'image du QR Code (si c'est un SVG, il faut le convertir ou utiliser un QR natif PDF)
    // Le plus simple pour le PDF est de générer le QR directement dedans
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  "CHECKED - POINTAGE BUREAU",
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromInt(
                      0xFF7B1B3B,
                    ), // Utilise PdfColor.fromInt
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  "Scanner ce code pour valider votre présence",
                  style: pw.TextStyle(fontSize: 14, color: PdfColors.grey700),
                ),
                pw.SizedBox(height: 40),

                // Génération du QR Code directement dans le PDF pour une qualité parfaite
                pw.Container(
                  padding: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300, width: 2),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(20),
                    ),
                  ),
                  child: pw.BarcodeWidget(
                    data: qrUrl,
                    width: 300,
                    height: 300,
                    barcode: pw.Barcode.qrCode(),
                  ),
                ),

                pw.SizedBox(height: 40),
                pw.Text(
                  "Généré le : ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
                ),
              ],
            ),
          );
        },
      ),
    );

    // Ouvre le menu d'impression natif (iOS/Android)
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'QR_Code_Checked.pdf',
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: clrAdmin),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.dmSans(color: Colors.grey, fontSize: 11),
          ),
          Text(
            value,
            style: GoogleFonts.dmSans(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
