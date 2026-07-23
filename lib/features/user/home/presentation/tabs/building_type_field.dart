import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:uber_eats/features/user/home/data/entities/building_type.dart';

class BuildingTypeField extends StatefulWidget {
  final BuildingType? selected;
  // final ValueChanged<BuildingType> onChanged;
  final Color bgColor, borderColor, textColor, hintColor, iconColor;
  final void Function(BuildingType type, Map<String, String> subFieldValues) onChanged;

  const BuildingTypeField({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
    required this.hintColor,
    required this.iconColor,
  });

  @override
  State<BuildingTypeField> createState() => _BuildingTypeFieldState();
}

class _BuildingTypeFieldState extends State<BuildingTypeField> {
  // Controllers for every possible sub-field
  final Map<String, TextEditingController> _ctrls = {};

  @override
  void dispose() {
    for (final c in _ctrls.values) c.dispose();
    super.dispose();
  }

  TextEditingController _ctrl(String key) {
    return _ctrls.putIfAbsent(key, () {
      final controller = TextEditingController();
      controller.addListener(_collectAndNotify);
      return controller;
    });
  }

  void _collectAndNotify() {
    if (widget.selected == null) return;

    final Map<String, String> values = {};
    for (final sf in widget.selected!.subFields) {
      final text = _ctrls[sf.key]?.text ?? '';
      values[sf.key] = text;
    }

    widget.onChanged(widget.selected!, values);
  }

  void _openSheet() {
    showModalBottomSheet(
      context:       context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BuildingTypeSheet(
        selected:  widget.selected,
        onSelect:  (type) {
          if (type != widget.selected) {
            for (final c in _ctrls.values) {
              c.clear();
            }
          }

          final Map<String, String> initialValues = {
            for (var sf in type.subFields) sf.key: _ctrls[sf.key]?.text ?? ''
          };

          widget.onChanged(type, initialValues);
          Navigator.of(context).pop();
        },
        bgColor:   widget.bgColor,
        textColor: widget.textColor,
        hintColor: widget.hintColor,
        iconColor: widget.iconColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasSelection = widget.selected != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Tappable trigger row ─────────────────────────────────────────
        GestureDetector(
          onTap: _openSheet,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: widget.bgColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: widget.borderColor),
            ),
            child: Row(children: [
              Icon(
                hasSelection
                    ? widget.selected!.icon
                    : Icons.domain_outlined,
                size: 18,
                color: hasSelection ? widget.textColor : widget.hintColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Building type',
                        style: TextStyle(fontSize: 11,
                            color: widget.hintColor,
                            fontWeight: FontWeight.w500)),
                    if (hasSelection) ...[
                      const SizedBox(height: 3),
                      Text(widget.selected!.label,
                          style: TextStyle(fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: widget.textColor)),
                    ],
                  ],
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded,
                  size: 18, color: widget.hintColor),
            ]),
          ),
        ),

        // ── Sub-fields (animated expand/collapse) ────────────────────────
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve:    Curves.easeOutCubic,
          child: widget.selected == null
              ? const SizedBox.shrink()
              : Column(
            children: widget.selected!.subFields.map((sf) {
              return Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 13),
                decoration: BoxDecoration(
                  color: widget.bgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: widget.borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sf.label,
                        style: TextStyle(fontSize: 11,
                            color: widget.hintColor,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _ctrl(sf.key),
                      validator: (value) {
                        if (sf.required && (value == null || value.trim().isEmpty)) {
                          return '${sf.label} is required';
                        }

                        return null;
                      },
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: widget.textColor,
                      ),
                      decoration: InputDecoration(
                        hintText: sf.hint,
                        hintStyle: TextStyle(
                          color: widget.hintColor,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        errorMaxLines: 2,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _BuildingTypeSheet extends StatelessWidget {
  final BuildingType? selected;
  final ValueChanged<BuildingType> onSelect;
  final Color bgColor, textColor, hintColor, iconColor;

  const _BuildingTypeSheet({
    required this.selected, required this.onSelect,
    required this.bgColor,  required this.textColor,
    required this.hintColor, required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, MediaQuery.of(context).padding.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: hintColor.withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),

          Text('Building type',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800,
                  color: textColor)),
          const SizedBox(height: 14),

          ...BuildingType.values.map((type) {
            final isSelected = type == selected;
            return GestureDetector(
              onTap: () => onSelect(type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? textColor.withOpacity(0.06)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? textColor : hintColor.withOpacity(0.3),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(children: [
                  Icon(type.icon, size: 20,
                      color: isSelected ? textColor : hintColor),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(type.label,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: isSelected
                                ? FontWeight.w700 : FontWeight.normal,
                            color: isSelected ? textColor : hintColor)),
                  ),
                  if (isSelected)
                    Icon(Icons.check_circle_rounded,
                        size: 20, color: textColor),
                ]),
              ),
            );
          }),
        ],
      ),
    );
  }
}