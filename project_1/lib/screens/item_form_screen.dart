import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ItemFormScreen extends StatefulWidget {
  final Map<String, dynamic>? item;

  const ItemFormScreen({super.key, this.item});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {  
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _nameCtrl.text = widget.item!['name'] ?? '';
      _categoryCtrl.text = widget.item!['category'] ?? '';
      _quantityCtrl.text = (widget.item!['quantity'] ?? '').toString();
      _priceCtrl.text = (widget.item!['price'] ?? '').toString();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _categoryCtrl.dispose();
    _quantityCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) return;

    final newItem = {
      'name': _nameCtrl.text.trim(),
      'category': _categoryCtrl.text.trim(),
      'quantity': int.tryParse(_quantityCtrl.text) ?? 0,
      'price': double.tryParse(_priceCtrl.text) ?? 0.0,
    };

    setState(() => _loading = true);

    try {
      if (widget.item == null) {
        await ApiService.createItem(
          name: _nameCtrl.text.trim(), category: _categoryCtrl.text.trim(), quantity: int.tryParse(_quantityCtrl.text) ?? 0, price: double.tryParse(_priceCtrl.text) ?? 0.0,
        );
      } else {
        await ApiService.updateItem(widget.item!['_id'], newItem);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            icon: Icon(icon, color: Colors.green),
            labelText: label,
            border: InputBorder.none,
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      setState(() => controller.clear());
                    },
                  )
                : null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.item != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Item" : "Add Item"),
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: Colors.white,
        ),
        backgroundColor: Colors.green,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildTextField(
              controller: _nameCtrl,
              label: "Item Name",
              icon: Icons.shopping_bag,
              validator: (val) =>
                  val == null || val.isEmpty ? "Enter name" : null,
            ),
            _buildTextField(
              controller: _categoryCtrl,
              label: "Category",
              icon: Icons.category,
            ),
            _buildTextField(
              controller: _quantityCtrl,
              label: "Quantity",
              icon: Icons.numbers,
              keyboardType: TextInputType.number,
            ),
            _buildTextField(
              controller: _priceCtrl,
              label: "Price",
              icon: Icons.currency_rupee,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                label: const Text(
                  "Cancel",
                  style: TextStyle(color: Colors.black54),

                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                icon: _loading
                    ? const SizedBox(
                        width: 5,
                        height: 5,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(isEditing ? Icons.save : Icons.add),
                label: Text(isEditing ? "Update Item" : "Add Item"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 30,vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _loading ? null : _saveItem,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
