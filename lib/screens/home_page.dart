import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import '../models/listing_input.dart';
import '../models/market_listing.dart';
import '../widgets/hamburger_menu.dart';
import '../widgets/listing_card.dart';
import '../widgets/select_category.dart';
import '../widgets/uniqu_wordmark.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _search = TextEditingController();
  String _branch = 'كل الفروع';
  bool _branchMenuOpen = false;
  String? _category;

  late final _market = BackendScope.of(context).watchMarket();

  static const _tabs = [
    (label: 'الكل', category: null),
    (label: 'كتب', category: 'الكتب'),
    (label: 'مستلزمات', category: 'المستلزمات'),
    (label: 'أجهزة', category: 'الأجهزة'),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<MarketListing> _filterListings(List<MarketListing> listings) {
    final query = _search.text.trim().toLowerCase();
    return listings
        .where(
          (listing) =>
              (_branch == 'كل الفروع' || listing.branch == _branch) &&
              (_category == null || listing.category == _category) &&
              listing.title.toLowerCase().contains(query),
        )
        .toList();
  }

  Future<void> _selectMoreCategories(BuildContext anchor) async {
    FocusScope.of(context).unfocus();
    final category = await SelectCategory.showMore(anchor, selected: _category);
    if (category != null && mounted) setState(() => _category = category);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<MarketListing>>(
    stream: _market,
    builder: (context, snapshot) => _buildMarket(
      _filterListings(snapshot.data ?? const []),
      loading: snapshot.connectionState == ConnectionState.waiting,
      failed: snapshot.hasError,
    ),
  );

  Widget _buildMarket(
    List<MarketListing> listings, {
    required bool loading,
    required bool failed,
  }) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: context.systemBars,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Directionality(
                  // The export places the first listing in the left column.
                  textDirection: TextDirection.ltr,
                  child: CustomScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
                        sliver: SliverToBoxAdapter(
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildHeader(),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 6),
                                  child: Divider(
                                    height: 9,
                                    thickness: 1,
                                    color: context.colors.outline,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _buildSearch(),
                                const SizedBox(height: 10),
                                _buildAddBanner(),
                                const SizedBox(height: 7),
                                _buildCategories(),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'أحدث الإعلانات',
                                        style: TextStyle(
                                          color: context.heading,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${listings.length} إعلانات',
                                      style: TextStyle(
                                        color: context.colors.onSurfaceVariant,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (listings.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: loading
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : failed
                                ? const Center(
                                    child: Text('تعذّر تحميل الإعلانات.'),
                                  )
                                : _buildEmptyState(),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                          sliver: SliverLayoutBuilder(
                            builder: (context, constraints) {
                              final textScale =
                                  MediaQuery.textScalerOf(context).scale(14) /
                                  14;
                              final columns =
                                  (constraints.crossAxisExtent /
                                          (140 * textScale))
                                      .floor()
                                      .clamp(1, 4);
                              return SliverGrid.builder(
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      crossAxisSpacing: 10,
                                      mainAxisSpacing: 10,
                                      mainAxisExtent:
                                          193 +
                                          (MediaQuery.textScalerOf(context)
                                                      .scale(14) -
                                                  14) *
                                              4,
                                    ),
                                itemCount: listings.length,
                                itemBuilder: (_, index) =>
                                    ListingCard.market(listings[index]),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48),
    child: Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Builder(
              builder: (anchor) => IconButton.filled(
                tooltip: 'فتح القائمة',
                onPressed: () => HamburgerMenu.show(anchor),
                style: IconButton.styleFrom(
                  backgroundColor: context.colors.surfaceContainerHighest,
                  foregroundColor: context.heading,
                  fixedSize: const Size(48, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.menu),
              ),
            ),
          ),
        ),
        Semantics(
          label: 'سوق الطلاب',
          header: true,
          child: const UniquWordmark(
            size: 24,
            textScaler: TextScaler.noScaling,
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth.clamp(0.0, 112.0);
                return SizedBox(
                  width: width,
                  child: PopupMenuButton<String>(
                    tooltip: 'اختيار الفرع',
                    position: PopupMenuPosition.under,
                    offset: const Offset(0, 5),
                    constraints: BoxConstraints(
                      minWidth: width,
                      maxWidth: width,
                    ),
                    color: context.colors.surface,
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,
                    menuPadding: const EdgeInsets.all(3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: context.colors.outline),
                    ),
                    onOpened: () {
                      FocusScope.of(context).unfocus();
                      setState(() => _branchMenuOpen = true);
                    },
                    onCanceled: () => setState(() => _branchMenuOpen = false),
                    onSelected: (branch) => setState(() {
                      _branch = branch;
                      _branchMenuOpen = false;
                    }),
                    itemBuilder: (_) => [
                      for (final branch in [
                        'كل الفروع',
                        ...campusBranches.values,
                      ])
                        PopupMenuItem(
                          value: branch,
                          height: 38,
                          padding: EdgeInsets.zero,
                          child: Semantics(
                            selected: branch == _branch,
                            child: Container(
                              width: double.infinity,
                              constraints: const BoxConstraints(minHeight: 38),
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: branch == _branch
                                    ? context.colors.surfaceContainerHighest
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                branch,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: context.heading,
                                  fontFamily: 'UniquTajawal',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        border: Border.all(color: context.colors.outline),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              _branch,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: context.heading,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _branchMenuOpen
                                ? Icons.expand_less
                                : Icons.expand_more,
                            size: 18,
                            color: context.heading,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildSearch() => TextField(
    controller: _search,
    onChanged: (_) => setState(() {}),
    textInputAction: TextInputAction.search,
    style: TextStyle(color: context.colors.onSurface, fontSize: 14),
    decoration: InputDecoration(
      hintText: 'ابحث عن كتاب، حاسبة، أو أي غرض…',
      hintStyle: TextStyle(
        color: context.colors.onSurfaceVariant,
        fontSize: 14,
      ),
      prefixIcon: Icon(
        Icons.search,
        color: context.colors.onSurfaceVariant,
        size: 21,
      ),
      suffixIcon: _search.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'مسح البحث',
              onPressed: () => setState(_search.clear),
              icon: const Icon(Icons.close, size: 18),
            ),
      filled: true,
      fillColor: context.colors.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: context.colors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: context.heading, width: 1.5),
      ),
    ),
  );

  void _openAddListing() {
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushNamed(
      addListingRoute,
      arguments: _branch == 'كل الفروع' ? null : _branch,
    );
  }

  Widget _buildAddBanner() {
    final dark = context.dark;
    return LayoutBuilder(
      builder: (context, bounds) {
        final width = bounds.maxWidth;
        return SizedBox(
          height: (width * 0.157).clamp(48.0, 104.0),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.asset(
                  dark
                      ? 'assets/images/banners/dark.png'
                      : 'assets/images/banners/ivory.png',
                  fit: BoxFit.fill,
                  semanticLabel: 'سوق الطلاب',
                ),
              ),
              // Keep the tap target at least as tall as the banner, including
              // the padding around the action in the supplied artwork.
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: width * (dark ? 0.35 : 0.39),
                child: Semantics(
                  button: true,
                  label: 'أضف إعلان',
                  excludeSemantics: true,
                  onTap: _openAddListing,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (dark)
                        Center(
                          child: SizedBox(
                            width: width * 0.30,
                            height: (width * 0.10).clamp(32.0, 68.0),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: const Color(0xFF62896B),
                                borderRadius: BorderRadius.circular(40),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                child: FittedBox(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.add,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'أضف إعلان',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _openAddListing,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategories() {
    final moreSelected = !_tabs.any((tab) => tab.category == _category);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.outline)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final tab in _tabs)
              _categoryButton(
                tab.label,
                selected: _category == tab.category,
                onPressed: () => setState(() => _category = tab.category),
              ),
            Builder(
              builder: (anchor) => _categoryButton(
                moreSelected ? _category! : 'المزيد',
                selected: moreSelected,
                onPressed: () => _selectMoreCategories(anchor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryButton(
    String label, {
    required bool selected,
    required VoidCallback onPressed,
  }) => Semantics(
    selected: selected,
    child: Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: selected ? context.colors.primary : Colors.transparent,
            width: 3,
          ),
        ),
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: context.heading,
          minimumSize: const Size(63, 35),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: const TextStyle(
            fontFamily: 'UniquTajawal',
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          shape: const RoundedRectangleBorder(),
        ),
        child: Text(label),
      ),
    ),
  );

  bool get _hasFilters =>
      _search.text.trim().isNotEmpty ||
      _branch != 'كل الفروع' ||
      _category != null;

  Widget _buildEmptyState() => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          _hasFilters ? Icons.search_off : Icons.inventory_2_outlined,
          color: context.colors.onSurfaceVariant,
          size: 36,
        ),
        const SizedBox(height: 12),
        Text(
          _hasFilters ? 'لا توجد إعلانات مطابقة' : 'لا توجد إعلانات بعد',
          style: TextStyle(color: context.heading, fontSize: 18),
        ),
        if (_hasFilters)
          TextButton(
            onPressed: () => setState(() {
              _search.clear();
              _branch = 'كل الفروع';
              _category = null;
            }),
            child: const Text('مسح البحث والفلاتر'),
          ),
      ],
    ),
  );
}
