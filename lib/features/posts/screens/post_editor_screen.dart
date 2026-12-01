import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/data/photo_storage.dart';
import '../../../shared/formatting.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_dropdown_field.dart';
import '../../../shared/widgets/app_field_label.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/network_photo.dart';
import '../../../shared/widgets/photo_overlay_button.dart';
import '../../auth/data/auth_repository.dart';
import '../../city/data/city.dart';
import '../../explore/data/city_catalog.dart';
import '../data/post_draft.dart';
import '../data/post_editor_repository.dart';
import '../widgets/draft_step_card.dart';
import '../widgets/place_picker_sheet.dart';
import 'post_details_screen.dart';

typedef PostEditorResult = ({int? postId, bool deleted});

class PostEditorScreen extends StatefulWidget {
  const PostEditorScreen({super.key, required this.draft, this.repository});

  final PostDraft draft;
  final PostEditorRepository? repository;

  static Future<PostEditorResult?> open(BuildContext context, PostDraft draft) {
    return Navigator.of(context).push<PostEditorResult>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PostEditorScreen(draft: draft),
      ),
    );
  }

  static Future<bool> create(BuildContext context, {int? cityId}) async {
    final result = await open(context, PostDraft(cityId: cityId));
    final postId = result?.postId;
    if (postId == null || !context.mounted) return false;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PostDetailsScreen(postId: postId),
      ),
    );
    return true;
  }

  @override
  State<PostEditorScreen> createState() => _PostEditorScreenState();
}

class _PostEditorScreenState extends State<PostEditorScreen> {
  static const _durations = [
    30,
    60,
    90,
    120,
    150,
    180,
    240,
    300,
    360,
    480,
    600,
    720,
    1440,
  ];

  final _formKey = GlobalKey<FormState>();
  late final PostDraft _draft = widget.draft;
  late final _title = TextEditingController(text: _draft.title);
  late final _description = TextEditingController(text: _draft.description);
  final _notes = <DraftStep, TextEditingController>{};
  late Future<(List<City>, List<PostCategory>)> _options = _loadOptions();
  bool _saving = false;
  String? _error;
  final _uploading = <Object>{};

  static const _maxStepPhotos = 6;

  PostEditorRepository get _repository =>
      widget.repository ?? PostEditorRepository.instance;

  Future<(List<City>, List<PostCategory>)> _loadOptions() async {
    final results = await Future.wait([
      _repository.getCities(),
      _repository.getCategories(),
    ]);
    return (results[0] as List<City>, results[1] as List<PostCategory>);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    for (final controller in _notes.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _notesFor(DraftStep step) => _notes.putIfAbsent(
    step,
    () => TextEditingController(text: step.description),
  );

  Future<void> _addPlace(City city) async {
    final place = await PlacePickerSheet.show(
      context,
      cityName: city.name,
      search: (query) => _searchPlaces(city, query),
      excludedPlaceIds: {
        for (final step in _draft.steps)
          if (step.place.id != null) step.place.id!,
      },
    );
    if (place == null || !mounted) return;

    var picked = place;
    if (place.isFromGoogle) {
      try {
        picked = await _repository.importGooglePlace(city.id, place);
      } catch (e) {
        if (mounted) setState(() => _error = errorMessage(e));
        return;
      }
      if (!mounted) return;
      if (_draft.steps.any((step) => step.place.id == picked.id)) {
        setState(() => _error = '${picked.name} is already in the route.');
        return;
      }
    }
    setState(() {
      _draft.steps.add(DraftStep(place: picked));
      _error = null;
    });
  }

  Future<List<CityPlace>> _searchPlaces(City city, String query) async {
    final results = await Future.wait([
      _repository.searchPlaces(city.id, query),
      _searchGooglePlaces(city, query),
    ]);
    final local = results[0];
    final knownGoogleIds = {
      for (final place in local)
        if (place.googlePlaceId != null) place.googlePlaceId!,
    };
    final knownNames = {
      for (final place in local) place.name.trim().toLowerCase(),
    };
    return [
      ...local,
      for (final place in results[1])
        if (!knownGoogleIds.contains(place.googlePlaceId) &&
            !knownNames.contains(place.name.trim().toLowerCase()))
          place,
    ];
  }

  Future<List<CityPlace>> _searchGooglePlaces(City city, String query) async {
    try {
      return await _repository.searchGooglePlaces(
        query,
        city: '${city.name}, ${city.country}',
      );
    } catch (e) {
      debugPrint('Google Places search failed: $e');
      return const [];
    }
  }

  void _removeStep(DraftStep step) {
    setState(() {
      _draft.steps.remove(step);
      _notes.remove(step)?.dispose();
    });
  }

  Future<void> _upload(Object key, Future<void> Function() action) async {
    setState(() => _uploading.add(key));
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _uploading.remove(key));
    }
  }

  void _pickCover() => _upload('cover', () async {
    final url = await PhotoStorage.instance.pickAndUpload(
      PhotoBuckets.collections,
    );
    if (url != null && mounted) setState(() => _draft.coverUrl = url);
  });

  void _addStepPhotos(DraftStep step) => _upload(step, () async {
    final urls = await PhotoStorage.instance.pickManyAndUpload(
      PhotoBuckets.collections,
      limit: _maxStepPhotos - step.photoUrls.length,
    );
    if (urls.isNotEmpty && mounted) {
      setState(() => step.photoUrls.addAll(urls));
    }
  });

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      _draft.steps.insert(newIndex, _draft.steps.removeAt(oldIndex));
    });
  }

  String? _validate() {
    if (_draft.cityId == null) return 'Choose a city.';
    if (_draft.categoryIds.isEmpty) return 'Choose at least one category.';
    if (_draft.durationMinutes == null) {
      return 'Choose how long the route takes.';
    }
    if (_draft.steps.isEmpty) return 'Add at least one place.';
    return null;
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState!.validate();
    final error = _validate();
    setState(() => _error = error);
    if (!formValid || error != null) return;

    _draft
      ..title = _title.text.trim()
      ..description = _description.text.trim();
    for (final step in _draft.steps) {
      step.description = _notesFor(step).text.trim();
    }

    setState(() => _saving = true);
    try {
      final id = await _repository.save(_draft);
      if (mounted) Navigator.of(context).pop((postId: id, deleted: false));
    } on PhotosNotSavedException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage(e.cause))),
      );
      Navigator.of(context).pop((postId: e.postId, deleted: false));
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete collection?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _saving = true);
    try {
      await _repository.delete(_draft.postId!);
      if (mounted) {
        Navigator.of(context).pop((postId: _draft.postId, deleted: true));
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<(List<City>, List<PostCategory>)>(
          future: _options,
          builder: (context, snapshot) {
            final header = _Header(
              title: _draft.isNew ? 'New collection' : 'Edit collection',
            );
            if (snapshot.connectionState != ConnectionState.done) {
              return Column(
                children: [
                  header,
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              );
            }
            if (snapshot.hasError) {
              return Column(
                children: [
                  header,
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Could not load the form.'),
                            const SizedBox(height: 16),
                            AppButton(
                              label: 'Try again',
                              onPressed: () =>
                                  setState(() => _options = _loadOptions()),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
            final (cities, categories) = snapshot.data!;
            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(25, 0, 25, 32),
                children: [header, ..._fields(cities, categories)],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _fields(List<City> cities, List<PostCategory> categories) {
    final city = cities.where((c) => c.id == _draft.cityId).firstOrNull;
    final durations = {
      ..._durations,
      if (_draft.durationMinutes != null) _draft.durationMinutes!,
    }.toList()..sort();

    return [
      AppDropdownField<City>(
        label: 'City',
        hint: 'Choose a city',
        items: cities,
        value: city,
        itemLabel: (c) => '${c.name}, ${c.country}',
        onChanged: _draft.steps.isEmpty && !_saving
            ? (c) => setState(() => _draft.cityId = c?.id)
            : null,
        bottomSpacing: _draft.steps.isEmpty ? 18 : 4,
      ),
      if (_draft.steps.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Text(
            'Remove all places to change the city.',
            style: AppTextStyles.caption.copyWith(color: AppColors.gray),
          ),
        ),
      AppTextField(
        controller: _title,
        label: 'Title',
        hint: 'e.g. Kazimierz food walk',
        textInputAction: TextInputAction.next,
        validator: (value) {
          final title = value?.trim() ?? '';
          if (title.isEmpty) return 'Enter a title';
          if (title.length > 200) return 'At most 200 characters';
          return null;
        },
      ),
      const AppFieldLabel('Categories'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final category in categories)
            _CategoryToggle(
              label: category.name,
              selected: _draft.categoryIds.contains(category.id),
              onTap: () => setState(() {
                if (!_draft.categoryIds.remove(category.id)) {
                  _draft.categoryIds.add(category.id);
                }
              }),
            ),
        ],
      ),
      const SizedBox(height: 18),
      AppTextField(
        controller: _description,
        label: 'Description',
        hint: 'What is this route about?',
        minLines: 3,
        maxLines: 6,
      ),
      const AppFieldLabel('Cover photo'),
      _CoverPicker(
        url: _draft.coverUrl,
        uploading: _uploading.contains('cover'),
        onPick: _saving ? null : _pickCover,
        onRemove: _saving ? null : () => setState(() => _draft.coverUrl = null),
      ),
      const SizedBox(height: 18),
      AppDropdownField<int>(
        label: 'Duration',
        hint: 'How long does it take?',
        items: durations,
        value: _draft.durationMinutes,
        itemLabel: (minutes) =>
            minutes == 1440 ? 'Full day' : formatDuration(minutes),
        onChanged: (minutes) =>
            setState(() => _draft.durationMinutes = minutes),
      ),
      const SizedBox(height: 10),
      Text(
        'Route',
        style: AppTextStyles.heading.copyWith(color: AppColors.dark),
      ),
      const SizedBox(height: 4),
      Text(
        'Add places in the order people should visit them.',
        style: AppTextStyles.caption.copyWith(color: AppColors.gray),
      ),
      const SizedBox(height: 14),
      ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        itemCount: _draft.steps.length,
        onReorderItem: _reorder,
        itemBuilder: (context, index) {
          final step = _draft.steps[index];
          return DraftStepCard(
            key: ObjectKey(step),
            index: index,
            step: step,
            notes: _notesFor(step),
            onRemove: () => _removeStep(step),
            uploadingPhotos: _uploading.contains(step),
            onAddPhotos:
                _saving || step.photoUrls.length >= _maxStepPhotos
                ? null
                : () => _addStepPhotos(step),
            onRemovePhoto: (index) =>
                setState(() => step.photoUrls.removeAt(index)),
          );
        },
      ),
      AppButton(
        label: 'Add place',
        icon: Icons.add_location_alt_outlined,
        variant: AppButtonVariant.secondary,
        onPressed: city == null || _saving ? null : () => _addPlace(city),
      ),
      const SizedBox(height: 28),
      if (_error != null) ...[
        Text(
          _error!,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
        const SizedBox(height: 12),
      ],
      AppButton(
        label: _draft.isNew ? 'Publish' : 'Save changes',
        size: AppButtonSize.large,
        isLoading: _saving,
        onPressed: _uploading.isEmpty ? _save : null,
      ),
      if (!_draft.isNew) ...[
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _saving ? null : _delete,
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete collection'),
        ),
      ],
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Transform.translate(
            offset: const Offset(-12, 0),
            child: IconButton(
              tooltip: 'Close',
              color: AppColors.dark,
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.heading.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.dark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryToggle extends StatelessWidget {
  const _CategoryToggle({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.lightBlue : AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.lightGray,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check, size: 14, color: AppColors.primary),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: AppTextStyles.small.copyWith(
                  color: selected ? AppColors.primary : AppColors.dark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverPicker extends StatelessWidget {
  const _CoverPicker({
    required this.url,
    required this.uploading,
    required this.onPick,
    required this.onRemove,
  });

  final String? url;
  final bool uploading;
  final VoidCallback? onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    if (url == null) {
      return AppButton(
        label: 'Add cover photo',
        icon: Icons.add_photo_alternate_outlined,
        variant: AppButtonVariant.secondary,
        isLoading: uploading,
        onPressed: onPick,
      );
    }
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            NetworkPhoto(urls: [url]),
            if (uploading)
              const ColoredBox(
                color: Colors.black26,
                child: Center(child: CircularProgressIndicator()),
              ),
            Positioned(
              top: 0,
              right: 0,
              child: Row(
                children: [
                  if (onPick != null && !uploading)
                    PhotoOverlayButton(
                      tooltip: 'Change cover photo',
                      onPressed: onPick!,
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                  if (onRemove != null && !uploading)
                    PhotoOverlayButton(
                      tooltip: 'Remove cover photo',
                      onPressed: onRemove!,
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
