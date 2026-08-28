import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/models/address_dto.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/widgets/app_loader.dart';
import 'package:uber_eats/core/widgets/app_snackbar.dart';
import 'package:uber_eats/features/user/home/data/entities/building_type.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/address_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/tabs/address_label_field.dart';
import 'package:uber_eats/features/user/home/presentation/tabs/building_type_field.dart';

class CreateNewAddressPage extends StatefulWidget {
  final String? placeId;
  final AddressDto? userAddress;

  const CreateNewAddressPage({super.key, this.placeId, this.userAddress})
    : assert(
        placeId != null || userAddress != null,
        'You must provide either a placeId or an existing address model',
      );

  @override
  State<CreateNewAddressPage> createState() => _CreateNewAddressPageState();
}

class _CreateNewAddressPageState extends State<CreateNewAddressPage> {
  final Dio _dio = Dio();
  final _formKey = GlobalKey<FormState>();
  bool _isSearching = false;
  final _instructionCtrl = TextEditingController();

  final _instructionFocus = FocusNode();
  String? _editingField;
  BuildingType? _buildingType;
  Map<String, String> _capturedSubFields = {};
  AddressLabel? _addressLabelType;
  String _resolvedLabelString = '';
  String? _addressId;

  bool get _isEditMode => widget.userAddress != null;

  double? _lat;
  double? _lng;

  String _street = '';
  String _city = '';
  String _state = '';
  String _country = '';
  String _postalCode = '';

  @override
  void initState() {
    super.initState();

    if (_isEditMode) {
      final addr = widget.userAddress!;

      _addressId = addr.id;
      _lat = addr.latitude;
      _lng = addr.longitude;
      _street = addr.street;
      _city = addr.city;
      _state = addr.state;
      _country = addr.country;
      _postalCode = addr.postalCode;

      _instructionCtrl.text = addr.deliveryInstructions ?? "";
      _resolvedLabelString = addr.label;

      if (addr.buildingType != null && addr.buildingType!.isNotEmpty) {
        try {
          _buildingType = BuildingType.values.firstWhere(
            (e) => e.name.toLowerCase() == addr.buildingType!.toLowerCase(),
          );
        } catch (_) {
          _buildingType = null;
        }
      }

      if (addr.buildingDetails != null) {
        _capturedSubFields = addr.buildingDetails!.map(
          (key, value) => MapEntry(key, value.toString()),
        );
      }
    } else {
      _onFetchGeoInfoByPlaceId(widget.placeId!);
    }
  }

  Future<void> _onFetchGeoInfoByPlaceId(String placeId) async {
    setState(() => _isSearching = true);

    try {
      final response = await _dio.get(
        "https://places.googleapis.com/v1/places/$placeId",
        options: Options(
          headers: {
            "X-Goog-Api-Key": AppConstants.googleMapsApiKey,
            "X-Goog-FieldMask":
                "displayName,formattedAddress,location,addressComponents",
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;

        print(json.encode(data));

        // Extract Coordinates
        final double? fetchedLat = data['location']?['latitude'];
        final double? fetchedLng = data['location']?['longitude'];

        // Extract Address Components Array
        final List<dynamic> components = data['addressComponents'] ?? [];

        String streetNumber = '';
        String routeName = '';
        String fetchedCity = '';
        String fetchedState = '';
        String fetchedCountry = '';
        String fetchedPostalCode = '';

        for (var component in components) {
          final List<dynamic> types = component['types'] ?? [];
          final String longName = component['longName'] ?? '';

          if (types.contains('street_number')) {
            streetNumber = component['longText'] ?? '';
          } else if (types.contains('route')) {
            routeName = component['longText'] ?? '';
          } else if (types.contains('locality')) {
            fetchedCity = component['longText'] ?? '';
          } else if (types.contains('administrative_area_level_1')) {
            fetchedState = component['longText'] ?? '';
          } else if (types.contains('country')) {
            fetchedCountry = component['longText'] ?? '';
          } else if (types.contains('postal_code')) {
            fetchedPostalCode = component['longText'] ?? '';
          }
        }

        String finalStreet = streetNumber.isNotEmpty
            ? "$streetNumber $routeName"
            : routeName;
        if (finalStreet.isEmpty) {
          finalStreet = data['displayName']?['text'] ?? '';
        }

        setState(() {
          _lat = fetchedLat;
          _lng = fetchedLng;
          _street = finalStreet;
          _city = fetchedCity;
          _state = fetchedState;
          _country = fetchedCountry;
          _postalCode = fetchedPostalCode;
          _isSearching = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching details for Place ID: $e");
      setState(() => _isSearching = false);
    }
  }

  void _startEditing(String field) {
    setState(() => _editingField = field);
    switch (field) {
      case 'instruction':
        Future.delayed(
          const Duration(milliseconds: 80),
          () => _instructionFocus.requestFocus(),
        );
    }
  }

  void _stopEditing() {
    setState(() => _editingField = null);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? const Color(0xFF111111) : const Color(0xFFF8F8F8);
    final cardBg = isDark ? const Color(0xFF1C1C1C) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF2A2A2A)
        : const Color(0xFFEEEEEE);
    final textPrimary = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final textSec = isDark ? const Color(0xFF888888) : const Color(0xFF888888);
    final accent = isDark ? const Color(0xFF8DC63F) : const Color(0xFF1A1A1A);

    return BlocConsumer<AddressBloc, AddressState>(
      listener: (context, state) {
        if (state.status == AddressSubmissionStatus.success) {
          AppSnackBar.show(
            context,
            "Address Saved Successfully!",
            type: AppToastType.success,
            duration: const Duration(seconds: 8),
          );
          Navigator.of(context).pop();
        }
        if (state.status == AddressSubmissionStatus.failure) {
          AppSnackBar.show(
            context,
            state.errorMessage ?? "Unable to create Order",
            type: AppToastType.error,
            duration: const Duration(seconds: 8),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.status == AddressSubmissionStatus.loading;
        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBg : const Color(0xFFF8F8F8),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              _isEditMode ? 'Edit Address' : 'Create Address',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: AppColors.primary,
              ),
            ),
          ),
          body: _isSearching
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : (_lat == null || _lng == null)
              ? const Center(child: Text("Failed to parse coordinates."))
              : Stack(
                  children: [
                    SafeArea(
                      child: Form(
                        key: _formKey,
                        child: ListView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: EdgeInsets.only(
                            bottom:
                                MediaQuery.of(context).viewInsets.bottom + 24,
                          ),
                          children: [
                            SizedBox(
                              height: 280,
                              child: _AddressMapSection(
                                isDark: isDark,
                                lat: _lat!,
                                lng: _lng!,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 16),

                                  // ── Section header ─────────────────────────────────────────
                                  const Padding(
                                    padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                                    child: Text(
                                      'SELECTED ADDRESS',
                                      style: TextStyle(
                                        color: AppColors.textGrey,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ),

                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkCard,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.darkBorder,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(top: 2),
                                          child: Icon(
                                            Icons.location_on_rounded,
                                            size: 18,
                                            color: AppColors.textGrey,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            '$_street $_city, $_state,\n'
                                            '$_postalCode',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: AppColors.textGrey,
                                              height: 1.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  // ── Editable fields ────────────────────────────────────────
                                  _EditableRow(
                                    label:
                                        'instruction for every delivery person',
                                    value: _instructionCtrl.text,
                                    ctrl: _instructionCtrl,
                                    focusNode: _instructionFocus,
                                    isEditing: _editingField == 'instruction',
                                    isDark: false,
                                    onEditTap: () =>
                                        _startEditing('instruction'),
                                    onDone: _stopEditing,
                                    bgColor: AppColors.darkCard,
                                    divColor: AppColors.darkBorder,
                                    textColor: AppColors.textGrey,
                                    hintColor: AppColors.textGreyLight,
                                    iconColor: AppColors.accent,
                                  ),

                                  const SizedBox(height: 4),

                                  BuildingTypeField(
                                    selected: _buildingType,
                                    onChanged: (type, subFields) {
                                      setState(() {
                                        _buildingType = type;
                                        _capturedSubFields = subFields;
                                      });

                                      print(
                                        "Building Type: ${type.label} | Map Payload: $_capturedSubFields",
                                      );
                                    },
                                    bgColor: cardBg,
                                    borderColor: borderColor,
                                    textColor: textPrimary,
                                    hintColor: textSec,
                                    iconColor: accent,
                                  ),

                                  const SizedBox(height: 4),

                                  AddressLabelField(
                                    bgColor: cardBg,
                                    borderColor: borderColor,
                                    textColor: textPrimary,
                                    hintColor: textSec,
                                    accentColor: accent,
                                    onChanged: (labelType, labelTextString) {
                                      setState(() {
                                        _addressLabelType = labelType;
                                        _resolvedLabelString =
                                            labelTextString; // Holds final text (e.g., "Home", "Work", or "Gym")
                                      });

                                      print(
                                        "Label Type Selected: $labelType | Saved Text Context: $_resolvedLabelString",
                                      );
                                    },
                                  ),

                                  const SizedBox(height: 24),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    child: OutlinedButton(
                                      onPressed:
                                          state.status ==
                                              AddressSubmissionStatus.loading
                                          ? null
                                          : () {
                                              if (_buildingType == null) {
                                                AppSnackBar.show(
                                                  context,
                                                  "Please choose a building type",
                                                  type: AppToastType.warning,
                                                  duration: const Duration(
                                                    seconds: 5,
                                                  ),
                                                );
                                                return;
                                              }

                                              if (_formKey.currentState!
                                                  .validate()) {
                                                if (_isEditMode) {
                                                  context.read<AddressBloc>().add(
                                                    UpdateSavedAddressEvent(
                                                      id: widget
                                                          .userAddress!
                                                          .id,
                                                      street: _street,
                                                      city: _city,
                                                      state: _state,
                                                      country: _country,
                                                      postalCode: _postalCode,
                                                      lat: _lat!,
                                                      lng: _lng!,
                                                      instructions:
                                                          _instructionCtrl.text,
                                                      buildingType:
                                                          _buildingType?.name ??
                                                          "",
                                                      buildingDetails:
                                                          _capturedSubFields,
                                                      addressLabel:
                                                          _resolvedLabelString,
                                                      isDefault:
                                                          false, // Or pass through widget.address!.isDefault
                                                    ),
                                                  );
                                                } else {
                                                  context.read<AddressBloc>().add(
                                                    SaveAddressToServerEvent(
                                                      street: _street,
                                                      city: _city,
                                                      state: _state,
                                                      country: _country,
                                                      postalCode: _postalCode,
                                                      lat: _lat!,
                                                      lng: _lng!,
                                                      instructions:
                                                          _instructionCtrl.text,
                                                      buildingType:
                                                          _buildingType?.name ??
                                                          "",
                                                      buildingDetails:
                                                          _capturedSubFields,
                                                      addressLabel:
                                                          _resolvedLabelString,
                                                      isDefault: false,
                                                    ),
                                                  );
                                                }
                                              }
                                            },
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(
                                          color: Color(0xFFDDDDDD),
                                        ),
                                        minimumSize: const Size(
                                          double.infinity,
                                          50,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        _isEditMode
                                            ? 'Update Address'
                                            : 'Save Address',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          color: AppColors.textGrey,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 10),
                                  // space for bottom button
                                ],
                              ),
                            ),

                            Container(
                              padding: EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                MediaQuery.of(context).padding.bottom + 12,
                              ),
                              color: Colors.transparent,
                              child: SizedBox(
                                height: 52,
                                child: ElevatedButton(
                                  onPressed:
                                      state.status ==
                                          AddressSubmissionStatus.loading
                                      ? null
                                      : () {
                                          if (_buildingType == null) {
                                            AppSnackBar.show(
                                              context,
                                              "Please choose a building type",
                                              type: AppToastType.warning,
                                              duration: const Duration(
                                                seconds: 8,
                                              ),
                                            );
                                            return;
                                          }

                                          if (_formKey.currentState!
                                              .validate()) {
                                            if (_isEditMode) {
                                              context.read<AddressBloc>().add(
                                                UpdateSavedAddressEvent(
                                                  id: widget.userAddress!.id,
                                                  street: _street,
                                                  city: _city,
                                                  state: _state,
                                                  country: _country,
                                                  postalCode: _postalCode,
                                                  lat: _lat!,
                                                  lng: _lng!,
                                                  instructions:
                                                      _instructionCtrl.text,
                                                  buildingType:
                                                      _buildingType?.name ?? "",
                                                  buildingDetails:
                                                      _capturedSubFields,
                                                  addressLabel:
                                                      _resolvedLabelString,
                                                  isDefault: true,
                                                ),
                                              );
                                            } else {
                                              context.read<AddressBloc>().add(
                                                SaveAddressToServerEvent(
                                                  street: _street,
                                                  city: _city,
                                                  state: _state,
                                                  country: _country,
                                                  postalCode: _postalCode,
                                                  lat: _lat!,
                                                  lng: _lng!,
                                                  instructions:
                                                      _instructionCtrl.text,
                                                  buildingType:
                                                      _buildingType?.name ?? "",
                                                  buildingDetails:
                                                      _capturedSubFields,
                                                  addressLabel:
                                                      _resolvedLabelString,
                                                  isDefault: true,
                                                ),
                                              );
                                            }
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryDark,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.location_on_rounded, size: 18),
                                      SizedBox(width: 8),
                                      Text(
                                        'Use this Address',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (isLoading)
                      AppLoader.overlay(label: "Saving your address..."),
                  ],
                ),
        );
      },
    );
  }
}

class _AddressMapSection extends StatefulWidget {
  final bool isDark;
  final double lat;
  final double lng;

  const _AddressMapSection({
    required this.isDark,
    required this.lat,
    required this.lng,
  });

  @override
  State<_AddressMapSection> createState() => _AddressMapSectionState();
}

class _AddressMapSectionState extends State<_AddressMapSection>
    with SingleTickerProviderStateMixin {
  final MapController _mapCtrl = MapController();
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  late LatLng _center;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulse = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _center = LatLng(widget.lat, widget.lng);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _mapCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 310,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapCtrl,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 14.5,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: false
                    ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png' // Responsive map style depending on theme
                    : 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.example.chill_Eats',
                retinaMode: true,
              ),
              AnimatedBuilder(
                animation: _pulse,
                builder: (_, __) => CircleLayer(
                  circles: [
                    CircleMarker(
                      point: _center,
                      radius: 22 + (_pulse.value * 14),
                      color: const Color(
                        0xFF1A1A1A,
                      ).withOpacity(0.06 * _pulse.value),
                      borderColor: const Color(
                        0xFF1A1A1A,
                      ).withOpacity(0.25 * _pulse.value),
                      borderStrokeWidth: 1.5,
                      useRadiusInMeter: false,
                    ),
                    CircleMarker(
                      point: _center,
                      radius: 10,
                      color: const Color(0xFF1A1A1A).withOpacity(0.15),
                      borderColor: Colors.black,
                      borderStrokeWidth: 2,
                      useRadiusInMeter: false,
                    ),
                  ],
                ),
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _center,
                    width: 32,
                    height: 32,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person_pin_circle_rounded,
                        color: Colors.black,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditableRow extends StatelessWidget {
  final String label;
  final String value;
  final TextEditingController ctrl;
  final FocusNode focusNode;
  final bool isEditing, isDark;
  final VoidCallback onEditTap, onDone;
  final Color bgColor, divColor, textColor, hintColor, iconColor;

  const _EditableRow({
    required this.label,
    required this.value,
    required this.ctrl,
    required this.focusNode,
    required this.isEditing,
    required this.isDark,
    required this.onEditTap,
    required this.onDone,
    required this.bgColor,
    required this.divColor,
    required this.textColor,
    required this.hintColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isEditing ? const Color(0xFF1A1A1A) : divColor,
          width: isEditing ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: hintColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Value or TextField
                  if (isEditing)
                    TextField(
                      controller: ctrl,
                      focusNode: focusNode,
                      onEditingComplete: onDone,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                      cursorColor: const Color(0xFF1A1A1A),
                      decoration: InputDecoration(
                        hintText: 'Enter ${label.toLowerCase()}',
                        hintStyle: TextStyle(color: hintColor, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: onEditTap,
                      child: Text(
                        ctrl.text.isEmpty ? '' : ctrl.text,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Pencil edit icon
            GestureDetector(
              onTap: isEditing ? onDone : onEditTap,
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  isEditing ? Icons.check_rounded : Icons.edit_outlined,
                  size: 17,
                  color: isEditing ? const Color(0xFF1A1A1A) : iconColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedLoadingIcon extends StatefulWidget {
  const _AnimatedLoadingIcon();

  @override
  State<_AnimatedLoadingIcon> createState() => _AnimatedLoadingIconState();
}

class _AnimatedLoadingIconState extends State<_AnimatedLoadingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationCtrl;

  @override
  void initState() {
    super.initState();
    _rotationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(); // Loop infinitely while mounted
  }

  @override
  void dispose() {
    _rotationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _rotationCtrl,
      child: const Icon(
        Icons.hourglass_top_rounded,
        size: 40,
        color: AppColors.accent,
      ),
    );
  }
}
