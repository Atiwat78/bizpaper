import 'package:hive/hive.dart';

part 'invoice.g.dart'; // บรรทัดนี้สำคัญมาก ห้ามลบ

@HiveType(typeId: 0)
class InvoiceItem {
  @HiveField(0)
  String description;

  @HiveField(1)
  double price;

  @HiveField(2)
  int quantity;

  InvoiceItem({
    required this.description,
    required this.price,
    required this.quantity,
  });

  double get total => price * quantity;
}

@HiveType(typeId: 1)
class Invoice extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String customerName;

  @HiveField(2)
  String customerAddress;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  List<InvoiceItem> items;

  @HiveField(5)
  bool isQuotation;

  @HiveField(6)
  String? remark;

  Invoice({
    required this.id,
    required this.customerName,
    this.customerAddress = '',
    required this.date,
    required this.items,
    this.isQuotation = true,
    this.remark,
  });

  double get grandTotal {
    return items.fold(0, (sum, item) => sum + item.total);
  }
}