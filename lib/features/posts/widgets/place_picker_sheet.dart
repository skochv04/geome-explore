import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../explore/data/city_catalog.dart';

class PlacePickerSheet extends StatefulWidget {
  const PlacePickerSheet({
    super.key,
    required this.cityName,
    required this.search,
    this.excludedPlaceIds = const {},
  });

  final String cityName;
  final Future<List<CityPlace>> Function(String query) search;
  final Set<int> excludedPlaceIds;

  static Future<CityPlace?> show(
    BuildContext context, {
    required String cityName,
    required Future<List<CityPlace>> Function(String query) search,
    Set<int> excludedPlaceIds = const {},
  }) {
    return showModalBottomSheet<CityPlace>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: PlacePickerSheet(
          cityName: cityName,
          search: search,
          excludedPlaceIds: excludedPlaceIds,
        ),
      ),
    );
  }

  @override
  State<PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends State<PlacePickerSheet> {
  final _query = TextEditingController();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _newPlaceForm = GlobalKey<FormState>();
  Timer? _debounce;
  Future<List<CityPlace>>? _results;
  bool _addingNew = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _results = value.trim().isEmpty ? null : widget.search(value);
      });
    });
  }

  void _startNewPlace() {
    _name.text = _query.text.trim();
    setState(() => _addingNew = true);
  }

  void _addNewPlace() {
    if (!_newPlaceForm.currentState!.validate()) return;
    final address = _address.text.trim();
    Navigator.of(context).pop(
      CityPlace(
        name: _name.text.trim(),
        address: address.isEmpty ? null : address,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          25,
          12,
          25,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.lightGray,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _addingNew ? 'New place' : 'Add a place',
              style: AppTextStyles.heading.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 16),
            if (_addingNew) ..._newPlaceFields() else ..._searchFields(),
          ],
        ),
      ),
    );
  }

  List<Widget> _searchFields() => [
    AppTextField(
      controller: _query,
      hint: 'Search places in ${widget.cityName}',
      textInputAction: TextInputAction.search,
      onChanged: _onQueryChanged,
      onSubmitted: _onQueryChanged,
      suffixIcon: const Icon(Icons.search, color: AppColors.primary, size: 20),
      bottomSpacing: 8,
    ),
    Flexible(
      child: _results == null
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Type a name or an address.',
                style: AppTextStyles.caption.copyWith(color: AppColors.gray),
              ),
            )
          : FutureBuilder<List<CityPlace>>(
              future: _results,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Could not search places. Try again.',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.gray,
                      ),
                    ),
                  );
                }
                final places = snapshot.data!
                    .where(
                      (place) => !widget.excludedPlaceIds.contains(place.id),
                    )
                    .toList();
                if (places.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No places found.',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.gray,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: places.length,
                  itemBuilder: (context, index) {
                    final place = places[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        place.isFromGoogle
                            ? Icons.travel_explore
                            : Icons.place_outlined,
                        color: AppColors.primary,
                      ),
                      trailing: place.isFromGoogle
                          ? Text(
                              'Google Maps',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.gray,
                              ),
                            )
                          : null,
                      title: Text(
                        place.name,
                        style: AppTextStyles.bodySemiBold.copyWith(
                          color: AppColors.dark,
                        ),
                      ),
                      subtitle: place.address == null
                          ? null
                          : Text(
                              place.address!,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.gray,
                              ),
                            ),
                      onTap: () => Navigator.of(context).pop(place),
                    );
                  },
                );
              },
            ),
    ),
    const SizedBox(height: 8),
    AppButton(
      label: 'Add a new place',
      icon: Icons.add_location_alt_outlined,
      variant: AppButtonVariant.secondary,
      onPressed: _startNewPlace,
    ),
  ];

  List<Widget> _newPlaceFields() => [
    Form(
      key: _newPlaceForm,
      child: Column(
        children: [
          AppTextField(
            controller: _name,
            label: 'Name',
            hint: 'e.g. Plac Nowy',
            textInputAction: TextInputAction.next,
            validator: (value) {
              final name = value?.trim() ?? '';
              if (name.isEmpty) return 'Enter a name';
              if (name.length > 200) return 'At most 200 characters';
              return null;
            },
          ),
          AppTextField(
            controller: _address,
            label: 'Address',
            hint: 'Optional',
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _addNewPlace(),
          ),
        ],
      ),
    ),
    AppButton(label: 'Add place', onPressed: _addNewPlace),
    const SizedBox(height: 8),
    TextButton(
      onPressed: () => setState(() => _addingNew = false),
      child: const Text('Back to search'),
    ),
  ];
}
