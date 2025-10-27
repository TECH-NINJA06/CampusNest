// pdf_viewer_page.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend/custom_pallete.dart';
// import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfViewerPage extends StatelessWidget {
  final String url;
  final String title;

  const PdfViewerPage({
    Key? key,
    required this.url,
    required this.title,
  }) : super(key: key);

  // Your theme colors
  final Color primaryColor = CustomPallete.primaryColor;
  final Color darkColor = CustomPallete.darkColor;
  final Color secondaryColor = CustomPallete.secondaryColor;
  final Color lightColor = CustomPallete.lightColor;
  final Color grayColor = CustomPallete.grayColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Themed AppBar
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primaryColor.withOpacity(0.9),darkColor],
            ),
          ),
        ),
        title: Text(
          title,
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      // Use the network PDF viewer
      // body: SfPdfViewer.network(
      //   url,
      // ),
    );
  }
}