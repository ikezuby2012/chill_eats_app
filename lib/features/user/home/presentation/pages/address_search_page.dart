import "dart:async";
import "dart:convert";

import "package:dio/dio.dart";
import "package:flutter/material.dart";
import "package:go_router/go_router.dart";
import "package:uber_eats/core/theme/app_theme.dart";
import "package:uber_eats/features/user/home/data/entities/address_search_result.dart";

import 'package:uber_eats/core/constants/app_constants.dart';
import "package:uber_eats/features/user/home/data/service/hive_history_service.dart";

class AddressSearchPage extends StatefulWidget {
  const AddressSearchPage({super.key});

  @override
  State<AddressSearchPage> createState() => _AddressSearchPageState();
}

class _AddressSearchPageState extends State<AddressSearchPage> {
  final _ctrl = TextEditingController();
  final _focusNode = FocusNode();
  final Dio _dio = Dio();

  // Timer? _debounce;

  static const _bgPage = Color(0xFF0F172A); // dark navy background
  static const _bgCard = Color(0xFF1E293B); // card surface
  static const _bgInput = Color(0xFF1E293B); // search input bg
  static const _selectedBg = Color(0xFF1E293B); // selected card bg
  static const _selectedBorder =
      AppColors.primaryDark; // red/orange selection ring
  static const _textPrimary = Colors.white;
  static const _textSec = Color(0xFF94A3B8);
  static const _divider = Color(0xFF334155);
  static const _sectionLabel = Color(0xFF64748B);

  List<AddressSearchResult> _results = [];
  List<AddressSearchResult> _recentSearches = [];
  String? _selectedId;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
    _loadHistory();
  }

  void _loadHistory() {
    setState(() {
      _recentSearches = HiveHistoryService.getRecentSearches();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      print(AppConstants.googleMapsApiKey);
      final response = await _dio.post(
        "https://places.googleapis.com/v1/places:autocomplete",
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "X-Goog-Api-Key": AppConstants.googleMapsApiKey,
            "X-Goog-FieldMask":
                "suggestions.placePrediction.text,suggestions.placePrediction.placeId",
          },
        ),
        data: {
          "input": query,
          "includedRegionCodes": ["NG", "US"],
        },
      );

      final data = response.data;

      final suggestions = data["suggestions"] as List?;

      setState(() {
        if (suggestions == null || suggestions.isEmpty) {
          _results = [];
        } else {
          _results = suggestions.map((s) {
            final prediction = s["placePrediction"];
            final fullText = prediction["text"]?["text"] ?? "";

            List<String> parts = fullText.split(',');
            String mainText = parts.isNotEmpty ? parts[0].trim() : fullText;
            String secondaryText = parts.length > 1
                ? parts.sublist(1).join(',').trim()
                : "";

            return AddressSearchResult(
              placeId: prediction["placeId"] ?? "",
              streetAddress: mainText,
              cityStateZip: secondaryText,
            );
          }).toList();
        }

        _isSearching = false;
      });
    } on DioException catch (dioError) {
      debugPrint('Google Places API Error: ${dioError.response?.data}');
      setState(() => _isSearching = false);
    } catch (e) {
      debugPrint('Google Places SDK Error: $e');
      setState(() => _isSearching = false);
    }
  }

  Future<void> _performSearch(String query) async {}

  void _selectResult(AddressSearchResult result) async {
    setState(() {
      _selectedId = result.placeId;
    });

    await HiveHistoryService.saveRecentSearch(result);

    final finalSelectedAddress =
        "${result.streetAddress}, ${result.cityStateZip}";
    debugPrint("Selected Location: $finalSelectedAddress");

    context.push('/create-new-address/${result.placeId}');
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
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Search bar ────────────────────────────────────────────────────
            Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              height: 52,
              decoration: BoxDecoration(
                color: _bgInput,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _divider),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  const Icon(Icons.search_rounded, color: _textSec, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      focusNode: _focusNode,
                      onChanged: _onQueryChanged,
                      style: const TextStyle(color: _textPrimary, fontSize: 15),
                      cursorColor: Colors.white,
                      decoration: const InputDecoration(
                        hintText: 'Search for address...',
                        hintStyle: TextStyle(color: _textSec, fontSize: 15),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  // Clear button
                  if (_ctrl.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _ctrl.clear();
                        setState(() {
                          _results = [];
                        });
                        _focusNode.requestFocus();
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: _textSec.withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 14),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Results ───────────────────────────────────────────────────────
            Expanded(
              child: _isSearching
                  ? _buildLoadingShimmer()
                  : _results.isEmpty
                  ? _buildEmptyState()
                  : _buildResultsList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section label
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Text(
            'SEARCH FOR NEW ADDRESS',
            style: TextStyle(
              color: _sectionLabel,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
        ),
        // Results list
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _results.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final result = _results[i];
              final isSelected = _selectedId == result.placeId;

              return GestureDetector(
                onTap: () => _selectResult(result),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: _bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? _selectedBorder : _divider,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Pin icon circle
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _selectedBorder.withOpacity(0.15)
                              : Colors.white.withOpacity(0.06),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.location_on_rounded,
                          size: 18,
                          color: isSelected ? _selectedBorder : _textSec,
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Address text
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              result.streetAddress,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: isSelected ? _textPrimary : _textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              result.cityStateZip,
                              style: const TextStyle(
                                fontSize: 12,
                                color: _textSec,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Checkmark on selected
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.check_circle_rounded,
                          color: _selectedBorder,
                          size: 18,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    if (_ctrl.text.isEmpty) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'SUGGESTIONS',
              style: TextStyle(
                color: _sectionLabel,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
          ),

          if (_recentSearches.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.only(top: 20, bottom: 12),
              child: Text(
                'RECENT SEARCHES',
                style: TextStyle(
                  color: _sectionLabel,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ),

            ..._recentSearches.map((item) {
              return _HintRow(
                icon: Icons.history_rounded,
                // Displays the specific cached street address text line dynamically
                label: '${item.streetAddress}, ${item.cityStateZip}',
                onTap: () {
                  // Populate search field or route immediately when an old result is tapped
                  _ctrl.text = item.streetAddress;
                  _onHistoryItemTapped(item);
                },
              );
            }).toList(),
          ],
        ],
      );
    }
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, color: _textSec, size: 48),
          SizedBox(height: 12),
          Text(
            'No results found',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Try a different search term',
            style: TextStyle(color: _textSec, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, __) => Container(
        height: 64,
        decoration: BoxDecoration(
          color: _bgCard,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _divider,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 13,
                  width: 180,
                  decoration: BoxDecoration(
                    color: _divider,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 10,
                  width: 120,
                  decoration: BoxDecoration(
                    color: _divider,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _onHistoryItemTapped(AddressSearchResult item) {
    context.push('/create-new-address/${item.placeId}');
  }
}

class _HintRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HintRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 17, color: const Color(0xFF94A3B8)),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Simple string extension used for mock data capitalisation
extension _StringX on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}
