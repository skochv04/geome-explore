import 'package:flutter/material.dart';

import '../features/auth/data/auth_repository.dart';
import '../features/city/data/city.dart';
import '../features/city/data/city_selection.dart';
import '../features/collections/screens/collections_screen.dart';
import '../features/collections/screens/collections_tab.dart';
import '../features/city/screens/city_screen.dart';
import '../features/explore/data/explore_filter.dart';
import '../features/explore/screens/explore_screen.dart';
import '../features/posts/screens/post_editor_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/saved/data/saved_posts_controller.dart';
import 'explore_link.dart';
import 'theme/app_colors.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _citySelection = CitySelection();
  int _selectedIndex = 0;
  ExploreFilter _exploreFilter = const ExploreFilter();
  int _exploreRevision = 0;
  int? _filterCityId;
  int _contentRevision = 0;
  CollectionsTab _collectionsTab = CollectionsTab.mine;

  @override
  void initState() {
    super.initState();
    _citySelection.addListener(_onCityChanged);
    _citySelection.restore();
    SavedPostsController.instance.start();
    ExploreLink.instance.addListener(_onExploreRequest);
  }

  Future<void> _onExploreRequest() async {
    final request = ExploreLink.instance.take();
    if (request == null) return;
    final cityId = request.cityId;
    if (cityId != null && cityId != _citySelection.selectedCity?.id) {
      City? city;
      for (final item in _citySelection.cities) {
        if (item.id == cityId) city = item;
      }
      if (city != null) {
        try {
          await _citySelection.select(city);
        } catch (_) {}
        if (!mounted) return;
      }
    }
    _openExplore(request.filter);
  }

  void _onCityChanged() {
    final cityId = _citySelection.selectedCity?.id;
    if (_filterCityId != cityId) {
      _filterCityId = cityId;
      _exploreFilter = const ExploreFilter();
      _exploreRevision++;
    }
    setState(() {});
  }

  @override
  void dispose() {
    ExploreLink.instance.removeListener(_onExploreRequest);
    _citySelection.removeListener(_onCityChanged);
    _citySelection.dispose();
    super.dispose();
  }

  static const _createTab = 2;
  static const _collectionsPage = 2;
  static const _profilePage = 3;

  Future<void> _create() async {
    if (!AuthRepository.instance.isLoggedIn) {
      setState(() => _selectedIndex = _profilePage);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Log in to create a collection.')),
        );
      return;
    }
    final created = await PostEditorScreen.create(
      context,
      cityId: _citySelection.selectedCity?.id,
    );
    if (!created || !mounted) return;
    setState(() {
      _contentRevision++;
      _exploreRevision++;
    });
  }

  void _openExplore(ExploreFilter filter) {
    setState(() {
      _exploreFilter = filter;
      _exploreRevision++;
      _selectedIndex = 1;
    });
  }

  Widget _explore() {
    if (_citySelection.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final city = _citySelection.selectedCity;
    if (city == null) {
      return Center(
        child: TextButton(
          onPressed: () => setState(() => _selectedIndex = 0),
          child: const Text('Choose a city in the City tab'),
        ),
      );
    }
    return ExploreScreen(
      key: ValueKey('${city.id}-$_exploreRevision'),
      city: city,
      initialFilter: _exploreFilter,
      onFilterChanged: (filter) => _exploreFilter = filter,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CitySelectionScope(
      selection: _citySelection,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Offstage(
              offstage: _selectedIndex != 0,
              child: CityScreen(
                key: ValueKey(_contentRevision),
                onExplore: _openExplore,
              ),
            ),
            if (_selectedIndex == 1) _explore(),
            if (_selectedIndex == _collectionsPage)
              CollectionsTabView(
                key: ValueKey(_contentRevision),
                initialTab: _collectionsTab,
                onTabChanged: (tab) => _collectionsTab = tab,
                onCreate: _create,
                onExplore: () => setState(() => _selectedIndex = 1),
              ),
            if (_selectedIndex == _profilePage)
              ProfileScreen(
                onOpenCollections: () => setState(() {
                  _collectionsTab = CollectionsTab.mine;
                  _selectedIndex = _collectionsPage;
                }),
              ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex < _createTab
              ? _selectedIndex
              : _selectedIndex + 1,
          onDestinationSelected: (index) {
            if (index == _createTab) {
              _create();
              return;
            }
            setState(
              () => _selectedIndex = index < _createTab ? index : index - 1,
            );
          },
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.lightBlue,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.location_city_outlined),
              selectedIcon: Icon(Icons.location_city),
              label: 'City',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Explore',
            ),
            NavigationDestination(icon: _CreateIcon(), label: 'Create'),
            NavigationDestination(
              icon: Icon(Icons.collections_bookmark_outlined),
              selectedIcon: Icon(Icons.collections_bookmark),
              label: 'Library',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateIcon extends StatelessWidget {
  const _CreateIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: const Icon(Icons.add, color: AppColors.white, size: 22),
    );
  }
}
