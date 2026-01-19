import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:hive/hive.dart'; // เพิ่ม import นี้
import 'models/invoice.dart';

class PdfGenerator {
  static const PdfColor primaryColor = PdfColor.fromInt(0xFF1A237E);

  static Future<Uint8List> generate(Invoice invoice) async {
    final pdf = pw.Document();
    
    // --- 1. ดึงข้อมูลร้านค้าจาก Settings ---
    final settings = Hive.box('settings');
    final companyName = settings.get('companyName', defaultValue: 'BizPaper Company');
    final companyAddress = settings.get('companyAddress', defaultValue: '123 ถนนตัวอย่าง...');
    final companyPhone = settings.get('companyPhone', defaultValue: '089-999-9999');
    final companyTaxId = settings.get('companyTaxId', defaultValue: '0105555555555');
    final paymentInfo = settings.get('paymentInfo', defaultValue: 'ธนาคาร: ...\nเลขบัญชี: ...');
    // ------------------------------------

    final fontData = await rootBundle.load("assets/fonts/THSarabunNew.ttf");
    final ttf = pw.Font.ttf(fontData);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        theme: pw.ThemeData.withFont(base: ttf, bold: ttf),
        build: (context) => [
          // ส่งตัวแปรเข้าไปใน Header
          _buildHeader(invoice, companyName, companyAddress, companyPhone, companyTaxId),
          pw.SizedBox(height: 20),
          _buildCustomerSection(invoice),
          pw.SizedBox(height: 20),
          _buildTable(invoice),
          pw.SizedBox(height: 15),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 6,
                // ส่งตัวแปรเข้าไปในส่วนการชำระเงิน
                child: _buildPaymentAndNotes(invoice, paymentInfo), 
              ),
              pw.SizedBox(width: 20),
              pw.Expanded(
                flex: 4,
                child: _buildTotalSection(invoice),
              ),
            ],
          ),
          pw.Spacer(),
          _buildSignatureSection(invoice, companyName), // ส่งชื่อร้านไปที่ลายเซ็นด้วย
        ],
      ),
    );

    return pdf.save();
  }

  // รับตัวแปรชื่อร้านเพิ่มเข้ามา
  static pw.Widget _buildHeader(Invoice invoice, String name, String address, String phone, String taxId) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded( // ใช้ Expanded กันข้อความยาวเกิน
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(name, style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: primaryColor)),
                  pw.SizedBox(height: 5),
                  pw.Text(address, style: const pw.TextStyle(color: PdfColors.grey700)),
                  pw.Text("โทร: $phone | เลขผู้เสียภาษี: $taxId", style: const pw.TextStyle(color: PdfColors.grey700)),
                ],
              ),
            ),
            _buildTitleBox(invoice),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Divider(color: PdfColors.grey300, thickness: 1),
      ],
    );
  }

  static pw.Widget _buildTitleBox(Invoice invoice) {
    final bg = invoice.isQuotation ? PdfColors.orange : PdfColors.green;
    final text = invoice.isQuotation ? "ใบเสนอราคา\nQUOTATION" : "ใบแจ้งหนี้\nINVOICE";
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: pw.BoxDecoration(color: bg, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4))),
      child: pw.Text(text, textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
    );
  }

  static pw.Widget _buildCustomerSection(Invoice invoice) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 6,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("ลูกค้า (Customer):", style: const pw.TextStyle(color: PdfColors.grey600)),
              pw.Text(invoice.customerName, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: primaryColor)),
              pw.Text(invoice.customerAddress),
            ],
          ),
        ),
        pw.Expanded(
          flex: 4,
          child: pw.Column(
            children: [
              _buildInfoRow("เลขที่เอกสาร:", invoice.id, isBold: true),
              _buildInfoRow("วันที่:", DateFormat('d MMM yyyy', 'th').format(invoice.date)),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildTable(Invoice invoice) {
    return pw.TableHelper.fromTextArray(
      headers: ['ลำดับ', 'รายการสินค้า', 'ราคา/หน่วย', 'จำนวน', 'รวมเงิน'],
      data: invoice.items.asMap().entries.map((entry) {
        final item = entry.value;
        return [
          (entry.key + 1).toString(),
          item.description,
          NumberFormat('#,##0.00').format(item.price),
          item.quantity.toString(),
          NumberFormat('#,##0.00').format(item.total),
        ];
      }).toList(),
      border: null,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: const pw.BoxDecoration(color: primaryColor),
      rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200))),
      cellPadding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 5),
      cellAlignments: {0: pw.Alignment.center, 1: pw.Alignment.centerLeft, 2: pw.Alignment.centerRight, 3: pw.Alignment.center, 4: pw.Alignment.centerRight},
    );
  }

  // รับข้อมูลการโอนเงินเข้ามา
  static pw.Widget _buildPaymentAndNotes(Invoice invoice, String paymentInfo) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (!invoice.isQuotation) ...[
          pw.Text("ข้อมูลการชำระเงิน (Payment Details):", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
          pw.SizedBox(height: 4),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4))),
            // แสดงข้อมูลที่ผู้ใช้กรอกมา
            child: pw.Text(paymentInfo, style: const pw.TextStyle(fontSize: 11)),
          ),
          pw.SizedBox(height: 10),
        ],
        
        pw.Text("หมายเหตุ (Notes):", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
        pw.Text(invoice.isQuotation ? "- ใบเสนอราคานี้มีผล 30 วัน" : "- กรุณาชำระเงินภายในกำหนด", style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700)),
      ],
    );
  }

  static pw.Widget _buildTotalSection(Invoice invoice) {
    return pw.Column(
      children: [
        _buildInfoRow("รวมเป็นเงิน:", NumberFormat('#,##0.00').format(invoice.grandTotal)),
        pw.Divider(),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text("ยอดสุทธิ:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
            pw.Text("${NumberFormat('#,##0.00').format(invoice.grandTotal)} บาท", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16, color: primaryColor)),
          ],
        ),
        pw.SizedBox(height: 5),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(5),
          color: PdfColors.grey100,
          child: pw.Text(
            "(${ThaiBahtConverter.convert(invoice.grandTotal)})",
            textAlign: pw.TextAlign.right,
            style: const pw.TextStyle(fontSize: 11),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildSignatureSection(Invoice invoice, String companyName) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        _buildSignatureLine(invoice.isQuotation ? "ผู้อนุมัติสั่งซื้อ" : "ผู้รับวางบิล / ผู้รับสินค้า"),
        _buildSignatureLine("ผู้มีอำนาจลงนาม ($companyName)"),
      ],
    );
  }

  static pw.Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(color: PdfColors.grey600)),
          pw.Text(value, style: pw.TextStyle(fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        ],
      ),
    );
  }

  static pw.Widget _buildSignatureLine(String label) {
    return pw.Column(
      children: [
        pw.Container(width: 150, decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey400)))),
        pw.SizedBox(height: 8),
        pw.Text(label, style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 10)),
        pw.SizedBox(height: 25),
        pw.Text("วันที่ _____/_____/_____", style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 10)),
      ],
    );
  }
}

class ThaiBahtConverter {
  static const _thaiNumber = ["ศูนย์", "หนึ่ง", "สอง", "สาม", "สี่", "ห้า", "หก", "เจ็ด", "แปด", "เก้า"];
  static const _thaiUnit = ["", "สิบ", "ร้อย", "พัน", "หมื่น", "แสน", "ล้าน"];

  static String convert(double amount) {
    if (amount == 0) return "ศูนย์บาทถ้วน";
    String numberStr = amount.toStringAsFixed(2);
    List<String> parts = numberStr.split('.');
    String bahtPart = parts[0];
    String satangPart = parts[1];
    String result = "";
    if (int.parse(bahtPart) > 0) result += _convertInteger(bahtPart) + "บาท";
    if (int.parse(satangPart) > 0) result += _convertInteger(satangPart) + "สตางค์";
    else result += "ถ้วน";
    return result;
  }

  static String _convertInteger(String numberStr) {
    String result = "";
    int length = numberStr.length;
    for (int i = 0; i < length; i++) {
      int digit = int.parse(numberStr[i]);
      int pos = length - i - 1;
      if (digit != 0) {
        if (pos == 0 && digit == 1 && length > 1) result += "เอ็ด";
        else if (pos == 1 && digit == 2) result += "ยี่";
        else if (pos == 1 && digit == 1) {} 
        else result += _thaiNumber[digit];
        result += _thaiUnit[pos % 6];
      }
    }
    return result;
  }
}