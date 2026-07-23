import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/models/address_dto.dart';
import 'package:uber_eats/core/service/location_service.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/utils/extension.dart';

class ChangeAddressSheet extends StatefulWidget {
  final List<AddressDto> savedAddresses;

  const ChangeAddressSheet({super.key, required this.savedAddresses});

  @override
  State<ChangeAddressSheet> createState() => _ChangeAddressSheetState();
}

class _ChangeAddressSheetState extends State<ChangeAddressSheet> {
  bool _isLocationLoading = false;

  Future<String?> getPointIdFromCoordinates(double lat, double lng) async {
    final String googleApiKey = AppConstants.googleMapsApiKey;
    final String url =
        "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$googleApiKey";

    try {
      final response = await Dio().get(url);

      if (response.statusCode == 200 && response.data["results"].isNotEmpty) {
        final firstResult = response.data["results"][0];

        final String placeId =
            firstResult["place_id"];
        final String formattedAddress = firstResult["formatted_address"];

        print("Found Point ID: $placeId");

        return placeId;
      }
    } catch (e) {
      print("Geocoding failed: $e");
    }
    return null;
  }

  Future<void> _onEnableCurrentLocation(BuildContext context) async {
    final addressMap = await LocationService.getCurrentGPSLocation();
    final pointId = await getPointIdFromCoordinates(
      addressMap.latitude,
      addressMap.longitude,
    );

    if (!context.mounted) return;

    if (pointId.isNotNullOrEmpty) {
      context.push('/create-new-address/${pointId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF121212) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: EdgeInsets.only(
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(width: 16),
                const Text(
                  'Create Address',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          ListTile(
            leading: Icon(
              Icons.access_time_filled,
              color: isDark ? AppColors.lightSurface : AppColors.darkSurface,
            ),
            title: const Text(
              'Deliver now',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark
                    ? const Color(0xFF1E1E1E)
                    : const Color(0xFFF3F3F3),
                foregroundColor: isDark ? Colors.white : Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Schedule',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: () => context.push(AppConstants.addressSearch),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E1E1E)
                      : const Color(0xFFF3F3F3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      color: isDark
                          ? AppColors.lightBg
                          : const Color(0xFFF3F3F3),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Enter a new address',
                          border: InputBorder.none,
                          hintStyle: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Nearby Target Selector Block
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Nearby',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.near_me_rounded),
            title: const Text(
              'Current location',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            trailing: ElevatedButton(
              // Disable the button tap action entirely while loading to prevent double clicks
              onPressed: _isLocationLoading
                  ? null
                  : () async {
                      setState(() => _isLocationLoading = true);

                      try {
                        // Execute your current location helper function
                        await _onEnableCurrentLocation(context);
                      } catch (e) {
                      } finally {
                        // Always verify widget is still alive in tree before updating state
                        if (mounted) {
                          setState(() => _isLocationLoading = false);
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark
                    ? AppColors.lightBg
                    : const Color(0xFFF3F3F3),
                foregroundColor: isDark ? Colors.white : Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                minimumSize: const Size(80, 36),
              ),
              child: _isLocationLoading
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: isDark ? AppColors.textDark : AppColors.textGrey,
                      ),
                    )
                  : Text(
                      'Enable',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: isDark ? AppColors.textDark : AppColors.textGrey,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),

          // Recent Locations Block
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Recent locations',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
          ...widget.savedAddresses.map((address) {
            return _buildRecentLocationRow(
              address.street,
              '${address.city}, ${address.state}',
              isDark,
              () {
                context.push('/edit-address', extra: address);
              },
            );
          }).toList(),
          // _buildRecentLocationRow('San Francisco Bay Area', 'CA', isDark),
          // _buildRecentLocationRow('Carlifornia City', 'CA', isDark),
        ],
      ),
    );
  }

  Widget _buildRecentLocationRow(
    String title,
    String subtitle,
    bool isDark,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(
        Icons.location_on_rounded,
        color: isDark ? AppColors.lightBg : const Color(0xFFF3F3F3),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
      trailing: IconButton(
        icon: Icon(
          Icons.edit_outlined,
          size: 18,
          color: isDark ? Colors.white54 : Colors.black54,
        ),
        onPressed: onTap,
      ),
    );
  }
}
