import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/theme/app_theme.dart';

class CreateNewAddressPage extends StatefulWidget {
  final String placeId;

  const CreateNewAddressPage({super.key, required this.placeId});

  @override
  State<CreateNewAddressPage> createState() => _CreateNewAddressPageState();
}

class _CreateNewAddressPageState extends State<CreateNewAddressPage> {
  final Dio _dio = Dio();
  bool _isSearching = false;
  final _nicknameCtrl = TextEditingController();

  final _nicknameFocus = FocusNode();
  String? _editingField;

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
    _onFetchGeoInfoByPlaceId(widget.placeId);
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

        // Formulate complete primary street component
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
      case 'nickname':
        Future.delayed(
          const Duration(milliseconds: 80),
          () => _nicknameFocus.requestFocus(),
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
        title: const Text(
          'Create Address',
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
          : SafeArea(
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + 24,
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
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.darkCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.darkBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                          label: 'Nickname (e.g., Home, Work)',
                          value: _nicknameCtrl.text,
                          ctrl: _nicknameCtrl,
                          focusNode: _nicknameFocus,
                          isEditing: _editingField == 'nickname',
                          isDark: false,
                          onEditTap: () => _startEditing('nickname'),
                          onDone: _stopEditing,
                          bgColor: AppColors.darkCard,
                          divColor: AppColors.darkBorder,
                          textColor: AppColors.textGrey,
                          hintColor: AppColors.textGreyLight,
                          iconColor: AppColors.accent,
                        ),

                        const SizedBox(height: 20),

                        // ── Save Address (outlined) ────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFDDDDDD)),
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Save Address',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 80),
                        // space for bottom button
                      ],
                    ),
                  ),

                  // ── Use this Address (sticky black button) ─────────────────────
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
                        onPressed: () {
                          // final saved = _buildSavedAddress();
                          Navigator.of(context).pop();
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

//
// // ══════════════════════════════════════════════════════════════════════════════
// // Screen 3 & 4 — Create & Edit Address Page
// // Light theme. Inline editable rows for Nickname, Floor/Apt/Suite, Instructions
// // ══════════════════════════════════════════════════════════════════════════════
// class CreateEditAddressPage extends StatefulWidget {
//   final AddressResult address;
//   const CreateEditAddressPage({super.key, required this.address});
//
//   @override
//   State<CreateEditAddressPage> createState() => _CreateEditAddressPageState();
// }
//
// class _CreateEditAddressPageState extends State<CreateEditAddressPage> {
//   final _nicknameCtrl     = TextEditingController();
//   final _floorCtrl        = TextEditingController();
//   final _instructionsCtrl = TextEditingController();
//
//   // Which field is in edit mode (only one at a time — inline editing)
//   String? _editingField; // 'nickname' | 'floor' | 'instructions'
//
//   final _nicknameFocus     = FocusNode();
//   final _floorFocus        = FocusNode();
//   final _instructionsFocus = FocusNode();
//
//   @override
//   void dispose() {
//     _nicknameCtrl.dispose();
//     _floorCtrl.dispose();
//     _instructionsCtrl.dispose();
//     _nicknameFocus.dispose();
//     _floorFocus.dispose();
//     _instructionsFocus.dispose();
//     super.dispose();
//   }
//
//   void _startEditing(String field) {
//     setState(() => _editingField = field);
//     switch (field) {
//       case 'nickname':
//         Future.delayed(const Duration(milliseconds: 80),
//                 () => _nicknameFocus.requestFocus());
//       case 'floor':
//         Future.delayed(const Duration(milliseconds: 80),
//                 () => _floorFocus.requestFocus());
//       case 'instructions':
//         Future.delayed(const Duration(milliseconds: 80),
//                 () => _instructionsFocus.requestFocus());
//     }
//   }
//
//   void _stopEditing() {
//     setState(() => _editingField = null);
//     FocusScope.of(context).unfocus();
//   }
//
//   SavedAddress _buildSavedAddress() => SavedAddress(
//     id:          DateTime.now().millisecondsSinceEpoch.toString(),
//     label:       widget.address.streetAddress.split(',').first,
//     sublabel:    widget.address.cityStateZip.split(',').last.trim(),
//     fullAddress: '${widget.address.streetAddress}, '
//         '${widget.address.cityStateZip}',
//     nickname:     _nicknameCtrl.text.trim().isEmpty
//         ? null : _nicknameCtrl.text.trim(),
//     floor:        _floorCtrl.text.trim().isEmpty
//         ? null : _floorCtrl.text.trim(),
//     instructions: _instructionsCtrl.text.trim().isEmpty
//         ? null : _instructionsCtrl.text.trim(),
//     latitude:    widget.address.latitude,
//     longitude:   widget.address.longitude,
//   );
//
//   @override
//   Widget build(BuildContext context) {
//     const bg          = Color(0xFFF8F8F8);
//     const cardBg      = Colors.white;
//     const textPrimary = Color(0xFF1A1A1A);
//     const textSec     = Color(0xFF888888);
//     const divider     = Color(0xFFEEEEEE);
//     const editIconColor = Color(0xFFAAAAAA);
//
//     return GestureDetector(
//       // Dismiss keyboard when tapping outside an editing field
//       onTap: _stopEditing,
//       child: Scaffold(
//         backgroundColor: bg,
//         appBar: AppBar(
//           backgroundColor: cardBg,
//           elevation: 0,
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back_ios_new_rounded,
//                 size: 18, color: textPrimary),
//             onPressed: () => Navigator.of(context).pop(),
//           ),
//           title: const Text('Create & Edit Address',
//               style: TextStyle(fontWeight: FontWeight.w800,
//                   fontSize: 17, color: textPrimary)),
//         ),
//         body: Column(children: [
//           Expanded(
//             child: ListView(
//               padding: EdgeInsets.zero,
//               children: [
//                 const SizedBox(height: 16),
//
//                 // ── Section header ─────────────────────────────────────────
//                 const Padding(
//                   padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
//                   child: Text('SELECTED ADDRESS',
//                       style: TextStyle(
//                           color: textSec, fontSize: 11,
//                           fontWeight: FontWeight.w700, letterSpacing: 1.0)),
//                 ),
//
//                 // ── Selected address card (read-only) ──────────────────────
//                 Container(
//                   margin: const EdgeInsets.symmetric(horizontal: 16),
//                   padding: const EdgeInsets.all(14),
//                   decoration: BoxDecoration(
//                     color: cardBg,
//                     borderRadius: BorderRadius.circular(14),
//                     border: Border.all(color: divider),
//                   ),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Padding(
//                         padding: EdgeInsets.only(top: 2),
//                         child: Icon(Icons.location_on_rounded,
//                             size: 18, color: textSec),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: Text(
//                           '${widget.address.streetAddress},\n'
//                               '${widget.address.cityStateZip}',
//                           style: const TextStyle(fontSize: 13,
//                               color: textPrimary, height: 1.5),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 12),
//
//                 // ── Editable fields ────────────────────────────────────────
//                 _EditableRow(
//                   label:        'Nickname (e.g., Home, Work)',
//                   value:        _nicknameCtrl.text,
//                   ctrl:         _nicknameCtrl,
//                   focusNode:    _nicknameFocus,
//                   isEditing:    _editingField == 'nickname',
//                   isDark:       false,
//                   onEditTap:    () => _startEditing('nickname'),
//                   onDone:       _stopEditing,
//                   bgColor:      cardBg,
//                   divColor:     divider,
//                   textColor:    textPrimary,
//                   hintColor:    textSec,
//                   iconColor:    editIconColor,
//                 ),
//
//                 _EditableRow(
//                   label:     'Floor/Apt/Suite',
//                   value:     _floorCtrl.text,
//                   ctrl:      _floorCtrl,
//                   focusNode: _floorFocus,
//                   isEditing: _editingField == 'floor',
//                   isDark:    false,
//                   onEditTap: () => _startEditing('floor'),
//                   onDone:    _stopEditing,
//                   bgColor:   cardBg,
//                   divColor:  divider,
//                   textColor: textPrimary,
//                   hintColor: textSec,
//                   iconColor: editIconColor,
//                 ),
//
//                 _EditableRow(
//                   label:     'Delivery Instructions',
//                   value:     _instructionsCtrl.text,
//                   ctrl:      _instructionsCtrl,
//                   focusNode: _instructionsFocus,
//                   isEditing: _editingField == 'instructions',
//                   isDark:    false,
//                   onEditTap: () => _startEditing('instructions'),
//                   onDone:    _stopEditing,
//                   bgColor:   cardBg,
//                   divColor:  divider,
//                   textColor: textPrimary,
//                   hintColor: textSec,
//                   iconColor: editIconColor,
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 // ── Save Address (outlined) ────────────────────────────────
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   child: OutlinedButton(
//                     onPressed: () {
//                       Navigator.of(context).pop(_buildSavedAddress());
//                     },
//                     style: OutlinedButton.styleFrom(
//                       side: const BorderSide(color: Color(0xFFDDDDDD)),
//                       minimumSize: const Size(double.infinity, 50),
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12)),
//                     ),
//                     child: const Text('Save Address',
//                         style: TextStyle(fontWeight: FontWeight.w700,
//                             fontSize: 15, color: textPrimary)),
//                   ),
//                 ),
//
//                 const SizedBox(height: 80), // space for bottom button
//               ],
//             ),
//           ),
//
//           // ── Use this Address (sticky black button) ─────────────────────
//           Container(
//             padding: EdgeInsets.fromLTRB(
//                 16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
//             color: cardBg,
//             child: SizedBox(
//               height: 52,
//               child: ElevatedButton(
//                 onPressed: () {
//                   final saved = _buildSavedAddress();
//                   Navigator.of(context).pop(saved);
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF1A1A1A),
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12)),
//                 ),
//                 child: const Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Icons.location_on_rounded, size: 18),
//                     SizedBox(width: 8),
//                     Text('Use this Address',
//                         style: TextStyle(fontWeight: FontWeight.w800,
//                             fontSize: 15)),
//                   ],
//                 ),
//               ),
//             ),
// // ),
//         ]),
//       ),
//     );
//   }
// }
//
// // ── Inline editable row ────────────────────────────────────────────────────────
// // When not editing: shows label on top, value (or empty state) below + pencil icon
// // When editing: replaces value with a focused TextField inline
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
                  // Label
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
