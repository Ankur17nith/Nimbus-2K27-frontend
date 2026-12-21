import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';

class InputField extends StatefulWidget {
  const InputField(
    this.label,
    this.controller, {
    super.key,
    this.dropdown = false,
    this.focus = false,
    this.onChanged,
    this.hint,
  });
  final String label;
  final TextEditingController controller;
  final bool dropdown, focus;
  final ValueChanged<String>? onChanged;
  final String? hint;
  @override
  State<InputField> createState() => _Input();
}

class _Input extends State<InputField> {
  final focus = FocusNode();
  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = context.n;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: color, width: 2),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkText(widget.label, size: 12, color: n.muted),
          ),
        SizedBox(
          height: 44,
          child: TextField(
            focusNode: focus,
            autofocus: widget.focus,
            controller: widget.controller,
            onChanged: widget.onChanged,
            textInputAction: TextInputAction.next,
            style: printStyle(14, bold: false, color: n.ink),
            cursorColor: n.accent,
            decoration: InputDecoration(
              hintText: widget.hint,
              contentPadding: const EdgeInsets.all(12),
              enabledBorder: border(n.ink),
              focusedBorder: border(n.accent),
              suffixIcon: widget.dropdown
                  ? const Icon(Icons.keyboard_arrow_down, size: 18)
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
