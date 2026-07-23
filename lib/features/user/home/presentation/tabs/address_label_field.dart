import 'package:flutter/material.dart';
import 'package:uber_eats/features/user/home/data/entities/building_type.dart';

class AddressLabelField extends StatefulWidget {
  final Color bgColor, borderColor, textColor, hintColor, accentColor;
  final void Function(AddressLabel label, String value) onChanged;

  const AddressLabelField({
    super.key,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
    required this.hintColor,
    required this.accentColor,
    required this.onChanged
  });

  @override
  State<AddressLabelField> createState() => _AddressLabelFieldState();
}

class _AddressLabelFieldState extends State<AddressLabelField> {
  AddressLabel? _selected;
  final _otherCtrl  = TextEditingController();
  final _otherFocus = FocusNode();

  @override
  void dispose() {
    _otherCtrl.dispose();
    _otherFocus.dispose();
    super.dispose();
  }

  void _select(AddressLabel label) {
    setState(() => _selected = label);

    // Clear custom input string if they switch away from "Other"
    if (label != AddressLabel.other) {
      _otherCtrl.clear();
    }

    _collectAndNotify();

    if (label == AddressLabel.other) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _otherFocus.requestFocus();
      });
    }
  }

  void _collectAndNotify() {
    if (_selected == null) return;

    String finalLabelValueText = '';

    if (_selected == AddressLabel.other) {
      finalLabelValueText = _otherCtrl.text.trim();
    } else {
      finalLabelValueText = _selected!.label;
    }

    widget.onChanged(_selected!, finalLabelValueText);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section label ────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Text('Address label',
              style: TextStyle(fontSize: 11, color: widget.hintColor,
                  fontWeight: FontWeight.w700, letterSpacing: 0.5)),
        ),

        // ── Animated horizontal chip list ─────────────────────────────────
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection:  Axis.horizontal,
            padding:          const EdgeInsets.symmetric(horizontal: 16),
            physics:          const BouncingScrollPhysics(),
            children: AddressLabel.values.map((lbl) {
              final active = _selected == lbl;
              return GestureDetector(
                onTap: () => _select(lbl),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve:    Curves.easeOutCubic,
                  margin:   const EdgeInsets.only(right: 10),
                  padding:  const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: active
                        ? widget.accentColor
                        : widget.bgColor,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: active
                          ? widget.accentColor
                          : widget.borderColor,
                      width: 1.5,
                    ),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    // Icon slides in when active
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      child: active
                          ? Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Icon(lbl.icon, size: 15,
                            color: _chipTextColor(active)),
                      )
                          : const SizedBox.shrink(),
                    ),
                    Text(lbl.label,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: active
                                ? FontWeight.w700 : FontWeight.w500,
                            color: _chipTextColor(active))),
                  ]),
                ),
              );
            }).toList(),
          ),
        ),

        // ── "Other" custom label input (animated expand) ──────────────────
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve:    Curves.easeOutCubic,
          child: _selected == AddressLabel.other
              ? Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: widget.bgColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: widget.accentColor, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Custom label name',
                      style: TextStyle(fontSize: 11,
                          color: widget.hintColor,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  TextField(
                    controller:   _otherCtrl,
                    focusNode:    _otherFocus,
                    style: TextStyle(fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: widget.textColor),
                    cursorColor:  widget.accentColor,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText:       'e.g. Gym, Parents, Vacation home',
                      hintStyle:      TextStyle(
                          color: widget.hintColor, fontSize: 14),
                      border:         InputBorder.none,
                      isDense:        true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),
          )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Color _chipTextColor(bool active) {
    if (!active) return widget.hintColor;
    // Use white on dark accent, black on light accent
    final luminance = widget.accentColor.computeLuminance();
    return luminance > 0.4 ? Colors.black : Colors.white;
  }
}