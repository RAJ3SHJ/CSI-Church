import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Types DD/MM/YYYY and adds the slashes by itself.
class DobFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue v) {
    final d = v.text.replaceAll(RegExp(r'[^0-9]'), '');
    final t = d.length > 8 ? d.substring(0, 8) : d;
    final b = StringBuffer();
    for (var i = 0; i < t.length; i++) {
      if (i == 2 || i == 4) b.write('/');
      b.write(t[i]);
    }
    final s = b.toString();
    return TextEditingValue(text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}

/// Empty is fine (optional). Otherwise must be a real past date, DD/MM/YYYY.
String? validateDob(String? v) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return null;
  final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(t);
  if (m == null) return 'Use DD/MM/YYYY';
  final d = int.parse(m.group(1)!), mo = int.parse(m.group(2)!), y = int.parse(m.group(3)!);
  final dt = DateTime(y, mo, d);
  if (y < 1900 || dt.day != d || dt.month != mo || dt.isAfter(DateTime.now())) {
    return 'Enter a valid date of birth';
  }
  return null;
}

/// Date of birth text field with a calendar button.
class DobField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  const DobField({super.key, required this.controller, this.label = 'Date of Birth (optional)'});

  Future<void> _pick(BuildContext context) async {
    DateTime initial = DateTime(1990);
    final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(controller.text);
    if (m != null) {
      initial = DateTime(int.parse(m.group(3)!), int.parse(m.group(2)!), int.parse(m.group(1)!));
    }
    final p = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (p != null) {
      controller.text =
          '${p.day.toString().padLeft(2, '0')}/${p.month.toString().padLeft(2, '0')}/${p.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [DobFormatter()],
      validator: validateDob,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'DD/MM/YYYY',
        suffixIcon: IconButton(
          icon: const Icon(Icons.calendar_month_outlined),
          onPressed: () => _pick(context),
        ),
      ),
    );
  }
}
