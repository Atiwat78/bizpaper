import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settingsBox = Hive.box('settings');

  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _taxIdCtrl = TextEditingController();
  final _paymentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // ดึงข้อมูลเก่ามาแสดง (ถ้าไม่มีให้ใช้ค่าเริ่มต้น)
    _nameCtrl.text = _settingsBox.get('companyName', defaultValue: 'BizPaper Company');
    _addressCtrl.text = _settingsBox.get('companyAddress', defaultValue: '123 ถนนตัวอย่าง แขวงทุ่งพญาไท เขตราชเทวี กทม. 10400');
    _phoneCtrl.text = _settingsBox.get('companyPhone', defaultValue: '089-999-9999');
    _taxIdCtrl.text = _settingsBox.get('companyTaxId', defaultValue: '0105555555555');
    _paymentCtrl.text = _settingsBox.get('paymentInfo', defaultValue: 'ธนาคาร: กสิกรไทย\nเลขบัญชี: 123-4-56789-0\nชื่อบัญชี: บจก. บิซเปเปอร์');
  }

  void _saveSettings() {
    _settingsBox.put('companyName', _nameCtrl.text);
    _settingsBox.put('companyAddress', _addressCtrl.text);
    _settingsBox.put('companyPhone', _phoneCtrl.text);
    _settingsBox.put('companyTaxId', _taxIdCtrl.text);
    _settingsBox.put('paymentInfo', _paymentCtrl.text);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('บันทึกข้อมูลร้านค้าเรียบร้อย!'), backgroundColor: Colors.green),
    );
    Navigator.pop(context); // บันทึกเสร็จแล้วปิดหน้านี้
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ตั้งค่าร้านค้า", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("ข้อมูลที่จะแสดงบนหัวบิล", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
            const SizedBox(height: 20),
            _buildTextField("ชื่อร้าน / บริษัท", _nameCtrl, Icons.store),
            _buildTextField("ที่อยู่", _addressCtrl, Icons.location_on, maxLines: 3),
            _buildTextField("เบอร์โทร / อีเมล", _phoneCtrl, Icons.phone),
            _buildTextField("เลขประจำตัวผู้เสียภาษี", _taxIdCtrl, Icons.confirmation_number),
            const Divider(height: 40),
            const Text("ข้อมูลการชำระเงิน (สำหรับใบแจ้งหนี้)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
            const SizedBox(height: 20),
            _buildTextField("รายละเอียดบัญชีธนาคาร", _paymentCtrl, Icons.account_balance_wallet, maxLines: 4),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveSettings,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A237E), foregroundColor: Colors.white),
                child: const Text("บันทึกข้อมูล", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController ctrl, IconData icon, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Padding(padding: const EdgeInsets.only(top: 12), child: Icon(icon, color: const Color(0xFF1A237E))),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          alignLabelWithHint: true,
        ),
      ),
    );
  }
}