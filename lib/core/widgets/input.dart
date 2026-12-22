import 'package:nimbus/core/paint/icons.dart';
import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';

class InputField extends StatefulWidget {
  const InputField(
    this.label,
    this.controller, {
    super.key,
    this.dropdown = false,
    this.options = const [],
    this.focus = false,
    this.onChanged,
    this.hint,
    this.picker,
    this.pickerIcon,
  });
  final List<String> options;
  final String label;
  final TextEditingController controller;
  final bool dropdown, focus;
  final ValueChanged<String>? onChanged;
  final String? hint;

  /// When set, the field is read only. A tap or the trailing icon runs it, and
  /// a non-null result replaces the text.
  final Future<String?> Function()? picker;
  final Widget? pickerIcon;
  @override
  State<InputField> createState() => _Input();
}

class _Input extends State<InputField> {
  final focus = FocusNode();

  Future<void> choose() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: context.n.paper,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final option in widget.options)
              ListTile(
                title: InkText(option),
                onTap: () => Navigator.pop(context, option),
              ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    widget.controller.text = choice;
    widget.onChanged?.call(choice);
    focus.unfocus();
  }

  Future<void> pick() async {
    final choice = await widget.picker!();
    if (!mounted || choice == null) return;
    widget.controller.text = choice;
    widget.onChanged?.call(choice);
  }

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
          child: Semantics(
            label: widget.label,
            child: TextField(
              onTapAlwaysCalled: true,
              readOnly: widget.picker != null,
              showCursor: widget.picker == null,
              onTap: () {
                if (widget.picker != null) {
                  pick();
                  return;
                }
                if (focus.hasFocus) {
                  focus.unfocus();
                }
              },
              onTapOutside: (_) => focus.unfocus(),
              onChanged: widget.onChanged,
              focusNode: focus,
              autofocus: widget.focus,
              controller: widget.controller,
              textInputAction: TextInputAction.next,
              style: printStyle(14, bold: false, color: n.ink),
              cursorColor: n.accent,
              decoration: InputDecoration(
                hintText: widget.hint,
                contentPadding: const EdgeInsets.all(12),
                enabledBorder: border(n.ink),
                focusedBorder: border(n.accent),
                suffixIcon: widget.dropdown
                    ? IconButton(
                        tooltip: 'Select ${widget.label.toLowerCase()}',
                        onPressed: widget.options.isEmpty ? null : choose,
                        icon: RotatedBox(
                          quarterTurns: 1,
                          child: glyph(Mark.next, n.ink, 17),
                        ),
                      )
                    : widget.picker != null
                    ? IconButton(
                        tooltip: 'Choose ${widget.label.toLowerCase()}',
                        onPressed: pick,
                        icon: widget.pickerIcon ?? const SizedBox.shrink(),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
