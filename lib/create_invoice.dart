import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'models/invoice.dart';

class CreateInvoiceScreen extends StatefulWidget {
  // รับข้อมูลใบเดิมมาด้วย (ถ้าจะแก้ไข)
  final Invoice? existingInvoice; 

  const CreateInvoiceScreen({super.key, this.existingInvoice});

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _customerNameCtrl;
  late TextEditingController _customerAddressCtrl;
  late TextEditingController _idCtrl;
  
  late DateTime _selectedDate;
  late bool _isQuotation;
  late List<InvoiceItem> _items;

  @override
  void initState() {
    super.initState();
    // ตรวจสอบว่ามีข้อมูลเก่าส่งมาไหม?
    if (widget.existingInvoice != null) {
      // --- โหมดแก้ไข (ดึงข้อมูลเดิมมาใส่) ---
      final old = widget.existingInvoice!;
      _customerNameCtrl = TextEditingController(text: old.customerName);
      _customerAddressCtrl = TextEditingController(text: old.customerAddress);
      _idCtrl = TextEditingController(text: old.id);
      _selectedDate = old.date;
      _isQuotation = old.isQuotation;
      // ก๊อปปี้รายการสินค้า (ต้องสร้าง List ใหม่ ไม่งั้นจะกระทบตัวแปรเดิม)
      _items = old.items.map((item) => InvoiceItem(
        description: item.description, 
        price: item.price, 
        quantity: item.quantity
      )).toList();
    } else {
      // --- โหมดสร้างใหม่ (เริ่มจากศูนย์) ---
      _customerNameCtrl = TextEditingController();
      _customerAddressCtrl = TextEditingController();
      _idCtrl = TextEditingController();
      _selectedDate = DateTime.now();
      _isQuotation = true;
      _items = [InvoiceItem(description: '', price: 0, quantity: 1)];
      
      // รันเลขที่อัตโนมัติเฉพาะตอนสร้างใหม่
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _generateNextInvoiceId();
      });
    }
  }

  void _generateNextInvoiceId() {
    // ถ้าเป็นการแก้ไข ไม่ต้องรันเลขใหม่
    if (widget.existingInvoice != null) return;

    final box = Hive.box<Invoice>('invoices');
    final count = box.length + 1;
    final prefix = _isQuotation ? 'QT' : 'INV';
    final year = DateTime.now().year;
    final number = count.toString().padLeft(3, '0'); 
    setState(() {
      _idCtrl.text = '$prefix-$year$number';
    });
  }

  double _calculateTotal() {
    return _items.fold(0, (sum, item) => sum + item.total);
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF1A237E);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        // เปลี่ยนชื่อหัวข้อตามโหมด
        title: Text(widget.existingInvoice != null ? "แก้ไขเอกสาร" : "สร้างเอกสารใหม่", 
          style: const TextStyle(fontWeight: FontWeight.bold)
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  _buildTypeButton("เสนอราคา", true),
                  _buildTypeButton("ใบแจ้งหนี้", false),
                ],
              ),
            ),
          )
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader("ข้อมูลเอกสาร"),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(child: _buildTextField(controller: _idCtrl, label: "เลขที่เอกสาร", icon: Icons.numbers)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: _pickDate,
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: "วันที่",
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              prefixIcon: const Icon(Icons.calendar_today, color: primaryColor),
                              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            ),
                            child: Text(DateFormat('d MMM yyyy', 'th').format(_selectedDate)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildSectionHeader("ลูกค้า"),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildTextField(controller: _customerNameCtrl, label: "ชื่อลูกค้า / บริษัท", icon: Icons.person_outline),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _customerAddressCtrl, label: "ที่อยู่ (ถ้ามี)", icon: Icons.location_on_outlined, maxLines: 2),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionHeader("รายการสินค้า"),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _items.add(InvoiceItem(description: '', price: 0, quantity: 1));
                      });
                    },
                    icon: const Icon(Icons.add_circle, color: primaryColor),
                    label: const Text("เพิ่มรายการ", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              ..._items.asMap().entries.map((entry) => _buildItemCard(entry.key, entry.value)).toList(),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("ยอดรวมสุทธิ", style: TextStyle(color: Colors.white, fontSize: 18)),
                    Text(
                      NumberFormat.currency(symbol: '฿').format(_calculateTotal()),
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _saveInvoice,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber[700],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 5,
                  ),
                  // เปลี่ยนข้อความปุ่มตามโหมด
                  child: Text(widget.existingInvoice != null ? "บันทึกการแก้ไข" : "บันทึกเอกสาร", 
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widgets ย่อย (เหมือนเดิม) ---
  Widget _buildTypeButton(String text, bool isQuote) {
    bool isSelected = _isQuotation == isQuote;
    return GestureDetector(
      onTap: () {
        setState(() {
          _isQuotation = isQuote;
          if (widget.existingInvoice == null) _generateNextInvoiceId();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text, style: TextStyle(color: isSelected ? const Color(0xFF1A237E) : Colors.white70, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(padding: const EdgeInsets.only(bottom: 8, left: 4), child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)));
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required IconData icon, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: (value) => value!.isEmpty ? 'กรุณากรอกข้อมูล' : null,
      style: const TextStyle(fontSize: 22, height: 1.5, color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 18),
        prefixIcon: Icon(icon, color: const Color(0xFF1A237E)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true, fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
    );
  }

  Widget _buildItemCard(int index, InvoiceItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    initialValue: item.description,
                    decoration: const InputDecoration(labelText: "ชื่อสินค้า", border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 12)),
                    onChanged: (val) => item.description = val,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    if (_items.length > 1) setState(() => _items.removeAt(index));
                  },
                )
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: item.price == 0 ? '' : item.price.toStringAsFixed(0),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "ราคา", border: OutlineInputBorder(), suffixText: "฿", contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 12)),
                    onChanged: (val) => setState(() => item.price = double.tryParse(val) ?? 0),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    initialValue: item.quantity.toString(),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "จำนวน", border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 12)),
                    onChanged: (val) => setState(() => item.quantity = int.tryParse(val) ?? 1),
                  ),
                ),
                const SizedBox(width: 10),
                Text(NumberFormat.currency(symbol: '').format(item.total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
              ],
            )
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context, initialDate: _selectedDate, firstDate: DateTime(2000), lastDate: DateTime(2100), locale: const Locale('th')
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _saveInvoice() {
    if (_formKey.currentState!.validate()) {
      final newInvoice = Invoice(
        id: _idCtrl.text,
        customerName: _customerNameCtrl.text,
        customerAddress: _customerAddressCtrl.text,
        date: _selectedDate,
        items: _items,
        isQuotation: _isQuotation,
      );

      final box = Hive.box<Invoice>('invoices');

      if (widget.existingInvoice != null) {
        // --- กรณีแก้ไข: บันทึกทับอันเดิม ---
        // ใช้ key ของข้อมูลเดิมเพื่อระบุตำแหน่งที่จะแก้ไข
        box.put(widget.existingInvoice!.key, newInvoice);
        
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("แก้ไขข้อมูลเรียบร้อย!"), backgroundColor: Colors.orange));
        
        // เด้งกลับไปหน้า Home (เดี๋ยว Preview จะปิดตัวเอง)
        Navigator.pop(context); 
        Navigator.pop(context); 
      } else {
        // --- กรณีสร้างใหม่: เพิ่มต่อท้าย ---
        box.add(newInvoice);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("บันทึกเอกสารเรียบร้อย!"), backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    }
  }
}