import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'models/invoice.dart';
import 'pdf_generator.dart';
import 'create_invoice.dart'; // เพิ่ม Import นี้

class PdfPreviewScreen extends StatelessWidget {
  final Invoice invoice;

  const PdfPreviewScreen({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(invoice.id, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        actions: [
          // ปุ่มแก้ไข (Pencil Icon)
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'แก้ไขเอกสาร',
            onPressed: () {
              // กดแล้วไปหน้าแก้ไข พร้อมส่งข้อมูลบิลใบนี้ไปด้วย
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => CreateInvoiceScreen(existingInvoice: invoice),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: PdfPreview(
        build: (format) => PdfGenerator.generate(invoice),
        pdfFileName: "${invoice.id}.pdf",
        canChangeOrientation: false,
        canDebug: false,
      ),
    );
  }
}