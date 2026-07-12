import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class ConnectWithMedesignOne extends StatelessWidget {
  final Map<String, dynamic> userData;

  ConnectWithMedesignOne({required this.userData});

  void _launchURL(String url) async {
    if (url.isNotEmpty) {
      Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        print("Could not launch $url");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 600;
        double iconSize = isMobile ? 35 : 40;
        double textSize = isMobile ? 28 : 35;
        double thankYouSize = isMobile ? 22 : 28;
        double interestSize = isMobile ? 18 : 24;

        return Column(
          children: [
            SizedBox(height: 20),
            FittedBox(
              child: Text("Thank you for exploring my Profile!",
                  style: GoogleFonts.blinker(
                    fontSize: thankYouSize,
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                  )),
            ),
            FittedBox(
              child: Text("I truly appreciate your time and interest in my work.",
                  style: GoogleFonts.blinker(
                    fontSize: interestSize,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600,
                  )),
            ),
            SizedBox(height: 20),
          ],
        );
      },
    );
  }

  Widget _socialIcon(String assetPath, String url) {
    return GestureDetector(
      onTap: () => _launchURL(url),
      child: Container(
        height: 40,
        width: 40,
        child: Image.asset(assetPath),
      ),
    );
  }
}
