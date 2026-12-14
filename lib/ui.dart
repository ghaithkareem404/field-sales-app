import 'package:flutter/material.dart';

import 'format.dart';

// UpKnowledge brand: navy #04203F and cream #F8DCBF.
const Color kPrimary = Color(0xFF04203F);
const Color kPrimaryDark = Color(0xFF021528);
const Color kCream = Color(0xFFF8DCBF);
const Color kCreamBg = Color(0xFFFCEEDD);
const Color kInk = Color(0xFF0B1B2E);
const Color kMuted = Color(0xFF55606E);
const Color kBorder = Color(0xFFE6DCCF);
const Color kBg = Color(0xFFFAF6F1);
const Color kTrack = Color(0xFFEFE6DA);
const Color kWarn = Color(0xFF9A3F06);
const Color kWarnBg = Color(0xFFFBE3D2);

void toast(BuildContext context, String msg) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(content: Text(msg)));
}

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color = Colors.white,
    this.borderColor = kBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  const Pill(this.text, {super.key, this.bg = kTrack, this.fg = kInk});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(text,
          style:
              TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

class Notice extends StatelessWidget {
  final String text;
  final bool warn;
  const Notice(this.text, {super.key, this.warn = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: warn ? kWarnBg : kCreamBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 13, height: 1.6, color: warn ? kWarn : kPrimaryDark)),
    );
  }
}

/// Label on one side, value on the other.
class KV extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;
  final Color? valueColor;
  const KV(this.label, this.value,
      {super.key, this.strong = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final size = strong ? 18.0 : 14.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(label,
                style: TextStyle(
                    fontSize: size,
                    color: strong ? kInk : kMuted,
                    fontWeight: strong ? FontWeight.w700 : FontWeight.w400)),
          ),
          const SizedBox(width: 12),
          Text(value,
              style: TextStyle(
                  fontSize: size,
                  color: valueColor ?? kInk,
                  fontWeight: strong ? FontWeight.w700 : FontWeight.w500)),
        ],
      ),
    );
  }
}

Future<int?> askNumber(BuildContext context,
    {required String title, required int initial, int? max}) {
  final controller = TextEditingController(text: '$initial');
  return showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        autofocus: true,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('إلغاء'),
        ),
        TextButton(
          onPressed: () {
            var v = parseInt(controller.text);
            if (max != null && v > max) v = max;
            Navigator.pop(ctx, v);
          },
          child: const Text('تم'),
        ),
      ],
    ),
  );
}

class QtyStepper extends StatelessWidget {
  final int value;
  final int max;
  final ValueChanged<int> onChanged;
  const QtyStepper({
    super.key,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  Widget _button(IconData icon, String label, VoidCallback? onTap) {
    return SizedBox(
      width: 44,
      height: 44,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(44, 44),
          foregroundColor: kInk,
          side: const BorderSide(color: Color(0xFFD8CDBF)),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Icon(icon, size: 20, semanticLabel: label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(Icons.remove, 'إنقاص الكمية',
            value > 0 ? () => onChanged(value - 1) : null),
        InkWell(
          onTap: () async {
            final v = await askNumber(context,
                title: 'الكمية', initial: value, max: max);
            if (v != null) onChanged(v);
          },
          child: SizedBox(
            width: 46,
            height: 44,
            child: Center(
              child: Text('$value',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
        _button(Icons.add, 'زيادة الكمية',
            value < max ? () => onChanged(value + 1) : null),
      ],
    );
  }
}

/// A product row with name, a line of detail and a quantity stepper.
class ProductQtyRow extends StatelessWidget {
  final String name;
  final String detail;
  final String? note;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;
  const ProductQtyRow({
    super.key,
    required this.name,
    required this.detail,
    this.note,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final noteText = note;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        borderColor: value > 0 ? kPrimary : kBorder,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(detail,
                      style: const TextStyle(fontSize: 12, color: kMuted)),
                  if (noteText != null) ...[
                    const SizedBox(height: 2),
                    Text(noteText,
                        style: const TextStyle(
                            fontSize: 12,
                            color: kPrimaryDark,
                            fontWeight: FontWeight.w600)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            QtyStepper(value: value, max: max, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// Bottom area that stays above the system navigation bar.
class BottomBar extends StatelessWidget {
  final List<Widget> children;
  const BottomBar({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: kBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}
