import 'package:flutter/material.dart';

enum BuildingType { house, apartment, office, hotel, other }

extension BuildingTypeX on BuildingType {
  String get label => switch (this) {
    BuildingType.house => 'House',
    BuildingType.apartment => 'Apartment',
    BuildingType.office => 'Office',
    BuildingType.hotel => 'Hotel',
    BuildingType.other => 'Other',
  };

  IconData get icon => switch (this) {
    BuildingType.house => Icons.house_outlined,
    BuildingType.apartment => Icons.apartment_outlined,
    BuildingType.office => Icons.business_outlined,
    BuildingType.hotel => Icons.hotel_outlined,
    BuildingType.other => Icons.more_horiz_rounded,
  };

  /// Which sub-fields to show after selection
  List<_SubField> get subFields => switch (this) {
    BuildingType.house => [
      _SubField(
        key: 'details',
        label: 'Additional details',
        hint: 'e.g. gate code, colour of door',
        required: true,
      ),
    ],
    BuildingType.apartment => [
      _SubField(key: 'unit', label: 'Unit / Floor', hint: 'e.g. Unit 4B'),
      _SubField(
        key: 'building',
        label: 'Building name',
        hint: 'e.g. Maple Court',
        required: true,
      ),
      _SubField(
        key: 'entry',
        label: 'Entry code',
        hint: 'e.g. #1234',
        required: true,
      ),
    ],
    BuildingType.office => [
      _SubField(
        key: 'business',
        label: 'Business name',
        hint: 'e.g. Acme Corp',
        required: true,
      ),
      _SubField(
        key: 'suite',
        label: 'Suite / Floor',
        hint: 'e.g. Suite 200',
        required: true,
      ),
    ],
    BuildingType.hotel => [
      _SubField(
        key: 'hotel',
        label: 'Hotel name',
        hint: 'e.g. Hilton Garden Inn',
        required: true,
      ),
      _SubField(
        key: 'room',
        label: 'Room number',
        hint: 'e.g. 512',
        required: true,
      ),
    ],
    BuildingType.other => [
      _SubField(
        key: 'suite',
        label: 'Suite / Floor',
        hint: 'e.g. Floor 3',
        required: true,
      ),
      _SubField(
        key: 'business',
        label: 'Business name',
        hint: 'e.g. Community Centre',
        required: true,
      ),
    ],
  };
}

class _SubField {
  final String key, label, hint;
  final bool required;

  const _SubField({
    required this.key,
    required this.label,
    required this.hint,
    this.required = false,
  });
}

enum AddressLabel { home, work, other }

extension AddressLabelX on AddressLabel {
  String get label => switch (this) {
    AddressLabel.home => 'Home',
    AddressLabel.work => 'Work',
    AddressLabel.other => 'Other',
  };

  IconData get icon => switch (this) {
    AddressLabel.home => Icons.home_outlined,
    AddressLabel.work => Icons.work_outline_rounded,
    AddressLabel.other => Icons.label_outline_rounded,
  };
}
