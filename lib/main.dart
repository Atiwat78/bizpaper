import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart'; // 1. เพิ่มตัวนี้แก้บั๊กวันที่ไทย
import 'models/invoice.dart';
import 'onboarding.dart'; // ต้องมั่นใจว่าไฟล์ onboarding.dart มีโค้ดหน้าสไลด์อยู่นะครับ
import 'create_invoice.dart'; // เพิ่มบรรทัดนี้
import 'pdf_preview.dart'; // เพิ่มบรรทัดนี้ด้านบน
import 'settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // 2. สั่งโหลดข้อมูล Format วันที่ภาษาไทย
  await initializeDateFormatting('th', null);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  Hive.registerAdapter(InvoiceAdapter());
  Hive.registerAdapter(InvoiceItemAdapter());
  
  await Hive.openBox<Invoice>('invoices'); // ของเดิม (มีแล้ว)

  // --- เติมบรรทัดนี้เพิ่มเข้าไปครับ! (สำคัญมาก) ---
  await Hive.openBox('settings'); 
  // ----------------------------------------

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BizPaper',
      theme: ThemeData(
        fontFamily: 'THSarabunNew',
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        primaryColor: const Color(0xFF1A237E),
        colorScheme: ColorScheme.fromSwatch().copyWith(
          secondary: const Color(0xFF283593),
        ),
        useMaterial3: true,
      ),
      // 3. เริ่มต้นที่หน้าแนะนำแอป (จากไฟล์ onboarding.dart)
      home: const OnboardingScreen(),
    );
  }
}

// 4. เปลี่ยนชื่อกลับเป็น HomeScreen (เพราะหน้านี้คือ Dashboard)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Box<Invoice> invoiceBox = Hive.box<Invoice>('invoices');

  double calculateTotalRevenue() {
    double total = 0;
    for (var i = 0; i < invoiceBox.length; i++) {
      final invoice = invoiceBox.getAt(i);
      if (invoice != null && !invoice.isQuotation) {
        total += invoice.grandTotal;
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: invoiceBox.listenable(),
        builder: (context, Box<Invoice> box, _) {
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 200.0,
                floating: false,
                pinned: true,
                backgroundColor: const Color(0xFF1A237E),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.settings, color: Colors.white),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const SettingsScreen()),
                      );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: false,
                  titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                  title: const Text(
                    "BizPaper",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),                    
                  ),
                  
                  
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [Color(0xFF283593), Color(0xFF1A237E)],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -20,
                          top: -20,
                          child: Icon(
                            Icons.description,
                            size: 150,
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 60,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "ยอดขายรวม (Total Revenue)",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 16,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                NumberFormat.currency(
                                  symbol: '฿',
                                ).format(calculateTotalRevenue()),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (box.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_open_outlined,
                          size: 70,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 1),
                        Text(
                          "ยังไม่มีเอกสาร",
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "เริ่มสร้างบิลใบแรกของคุณได้เลย",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final invoice = box.getAt(box.length - 1 - index);
                      if (invoice == null) return const SizedBox();
                      return _buildInvoiceCard(invoice);
                    }, childCount: box.length),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const CreateInvoiceScreen(),
            ),
          );
        },
        backgroundColor: const Color(0xFF1A237E),
        elevation: 4,
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        label: const Text(
          "สร้างเอกสาร",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ก๊อปปี้ไปวางทับอันเดิมใน lib/main.dart ครับ
  Widget _buildInvoiceCard(Invoice invoice) {
    // ใช้ Dismissible ครอบเพื่อให้ปัดลบได้
    return Dismissible(
      // key ต้องไม่ซ้ำกัน (ใช้ key ของ Hive)
      key: Key(invoice.key.toString()),
      direction: DismissDirection.endToStart, // ปัดจากขวาไปซ้ายเท่านั้น
      // พื้นหลังสีแดงตอนปัด
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 30),
      ),

      // เมื่อปัดสุดแล้วให้ทำอะไร?
      onDismissed: (direction) {
        // ลบออกจากฐานข้อมูล
        invoice.delete();

        // แจ้งเตือนผู้ใช้
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("ลบเอกสาร ${invoice.id} แล้ว"),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      },

      // ส่วนการ์ดใบเดิม (โค้ดเดิมของคุณ)
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PdfPreviewScreen(invoice: invoice),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: invoice.isQuotation
                      ? const Color(0xFFFFF3E0)
                      : const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  invoice.isQuotation
                      ? Icons.sticky_note_2_outlined
                      : Icons.receipt_long_outlined,
                  color: invoice.isQuotation
                      ? Colors.orange[800]
                      : Colors.green[800],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      invoice.customerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      invoice.id,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                    Text(
                      DateFormat('d MMM yyyy', 'th').format(invoice.date),
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    NumberFormat.simpleCurrency(
                      name: '',
                    ).format(invoice.grandTotal),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Color(0xFF1A237E),
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: invoice.isQuotation
                          ? Colors.orange.withOpacity(0.1)
                          : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      invoice.isQuotation ? "เสนอราคา" : "เก็บเงินแล้ว",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: invoice.isQuotation
                            ? Colors.orange[800]
                            : Colors.green[800],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
