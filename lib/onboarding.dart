import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'main.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // สีหลักของธีม (Deep Navy)
    const primaryColor = Color(0xFF1A237E);
    // สีทองสำหรับตัดขอบให้ดูหรู (ถ้าไม่ชอบเปลี่ยนเป็น primaryColor ได้)
    const accentColor = Color(0xFFD4AF37); 

    return IntroductionScreen(
      pages: [
        PageViewModel(
          title: "สร้างเอกสารอย่างมือโปร",
          body: "เปลี่ยนบิลเขียนมือ เป็นใบเสนอราคาและใบแจ้งหนี้ PDF สุดหรู ส่งลูกค้าได้ทันที",
          image: _buildLuxuryImage(Icons.verified_user_outlined, primaryColor, accentColor),
          decoration: _pageDecoration(primaryColor),
        ),
        PageViewModel(
          title: "จัดการง่าย ไม่ต้องใช้เน็ต",
          body: "ข้อมูลเก็บอยู่ในเครื่องคุณ ปลอดภัย 100% ออกบิลได้ทุกที่แม้ไม่มีสัญญาณ",
          image: _buildLuxuryImage(Icons.wifi_off_rounded, primaryColor, accentColor),
          decoration: _pageDecoration(primaryColor),
        ),
        PageViewModel(
          title: "ดูยอดขายได้ทันที",
          body: "Dashboard สรุปรายรับ รู้ทันทีว่าเดือนนี้ขายดีแค่ไหน",
          image: _buildLuxuryImage(Icons.pie_chart_outline_rounded, primaryColor, accentColor),
          decoration: _pageDecoration(primaryColor),
        ),
      ],
      onDone: () => _goToHome(context),
      onSkip: () => _goToHome(context),
      showSkipButton: true,
      // ปรับปุ่มให้ดูเข้มขึ้น
      skip: const Text("ข้าม", style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor, fontSize: 16)),
      next: const Icon(Icons.arrow_forward, color: primaryColor, size: 30),
      done: const Text("เริ่มใช้งาน", style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor, fontSize: 18)),
      
      dotsDecorator: DotsDecorator(
        size: const Size.square(10.0),
        activeSize: const Size(25.0, 10.0),
        activeColor: primaryColor,
        color: primaryColor.withOpacity(0.3), // สีจุดที่ไม่ได้เลือกให้เข้มขึ้นนิดนึง
        spacing: const EdgeInsets.symmetric(horizontal: 3.0),
        activeShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25.0)),
      ),
    );
  }

  // ฟังก์ชันสร้างรูป Icon แบบหรูหรา (Gradient + Border)
  Widget _buildLuxuryImage(IconData icon, Color primary, Color accent) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(35), // ขยายวงกลมให้ใหญ่ขึ้นอีกนิด
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // เพิ่ม Gradient ไล่สีให้ดูมีมิติ
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              primary.withOpacity(0.1), // สีเริ่ม (จาง)
              primary.withOpacity(0.3), // สีจบ (เข้มขึ้น)
            ],
          ),
          // เพิ่มขอบสีทองบางๆ ตัดให้คมชัด
          border: Border.all(color: accent.withOpacity(0.5), width: 2),
          boxShadow: [
             BoxShadow(
              color: primary.withOpacity(0.1),
              blurRadius: 20,
              spreadRadius: 5,
              offset: const Offset(0, 10), // เงาฟุ้งๆ ด้านล่าง
            )
          ]
        ),
        child: Icon(icon, size: 100, color: primary), // ตัวไอคอนสีเข้มชัดเจน
      ),
    );
  }

  PageDecoration _pageDecoration(Color primaryColor) {
    return PageDecoration(
      // หัวข้อ: ใหญ่ หนา สีเข้ม
      titleTextStyle: TextStyle(fontSize: 32.0, fontWeight: FontWeight.bold, color: primaryColor, fontFamily: 'THSarabunNew'),
      // เนื้อหา: เปลี่ยนจากสีเทา เป็นสีน้ำเงินเข้ม (ให้อ่านชัด)
      bodyTextStyle: TextStyle(fontSize: 22.0, color: primaryColor.withOpacity(0.8), fontFamily: 'THSarabunNew', height: 1.5),
      bodyPadding: const EdgeInsets.fromLTRB(24.0, 10.0, 24.0, 24.0), // เพิ่ม Padding ให้ดูโปร่ง
      pageColor: Colors.white,
      imagePadding: const EdgeInsets.only(top: 40, bottom: 20), // จัดระยะรูปภาพใหม่
    );
  }

  void _goToHome(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }
}