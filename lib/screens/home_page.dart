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
  bool _branchMenuOpen = false;
  String _branch = 'كل الفروع';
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
                      SliverAppBar(
                        primary: false,
                        automaticallyImplyLeading: false,
                        toolbarHeight: 52,
                        floating: true,
                        snap: true,
                        backgroundColor: Theme.of(context)
                            .scaffoldBackgroundColor,
                        surfaceTintColor: Colors.transparent,
                        scrolledUnderElevation: 0,
                        titleSpacing: 14,
                        title: Directionality(
                          textDirection: TextDirection.rtl,
                          child: _buildHeader(),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
                        sliver: SliverToBoxAdapter(
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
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
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      mainAxisExtent:
                                          207 +
                                          (MediaQuery.textScalerOf(context)
                                                      .scale(14) -
                                                  14) *
                                              4.5,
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
              builder: (anchor) => IconButton(
                tooltip: 'فتح القائمة',
                onPressed: () => HamburgerMenu.show(anchor),
                style: IconButton.styleFrom(
                  foregroundColor: context.heading,
                  fixedSize: const Size(48, 48),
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
            child: CompactSelector(
              tooltip: 'اختيار الفرع',
              branch: true,
              options: ['كل الفروع', ...campusBranches.values],
              selected: _branch,
              onOpenChanged: (open) => setState(() => _branchMenuOpen = open),
              onSelected: (branch) => setState(() => _branch = branch),
              child: SizedBox(
                height: 46,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _branch,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: context.colors.onSurface,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: context.colors.primary,
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        _branchMenuOpen ? Icons.expand_less : Icons.expand_more,
                        size: 18,
                        color: context.colors.primary,
                      ),
                    ],
                  ),
                ),
              ),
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
        final height = (width * 0.157).clamp(48.0, 104.0);
        return SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Semantics(
                  image: true,
                  label: 'سوق الطلاب',
                  child: dark ? const _DarkMarketBanner() : _bannerArt,
                ),
              ),
              // Cover the baked-in label inside the artwork's button border.
              Positioned(
                left: width * 39 / 724,
                width: width * 218 / 724,
                top: height * 28 / 114,
                bottom: height * 28 / 114,
                child: ExcludeSemantics(
                  child: ColoredBox(
                    color: dark
                        ? const Color(0xFF62896B)
                        : const Color(0xFFF8FAF3),
                    child: FittedBox(
                      child: Row(
                        textDirection: TextDirection.ltr,
                        children: [
                          Icon(
                            Icons.add_rounded,
                            size: 20,
                            color: dark ? Colors.white : context.heading,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'أضف إعلان',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: dark ? Colors.white : context.heading,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: width * 0.39,
                child: Semantics(
                  button: true,
                  label: 'أضف إعلان',
                  excludeSemantics: true,
                  onTap: _openAddListing,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _openAddListing,
                    ),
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
                icon:
                    CompactSelector.categoryIcons[tab.category] ??
                    Icons.grid_view_rounded,
                selected: _category == tab.category,
                onPressed: () => setState(() => _category = tab.category),
              ),
            CompactSelector(
              tooltip: 'المزيد من الفئات',
              options: listingCategories.values,
              selected: _category,
              onSelected: (category) => setState(() => _category = category),
              child: _categoryButton(
                moreSelected ? _category! : 'المزيد',
                icon: Icons.expand_more_rounded,
                selected: moreSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryButton(
    String label, {
    required IconData icon,
    required bool selected,
    VoidCallback? onPressed,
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
          disabledForegroundColor: context.heading,
          minimumSize: const Size(63, 35),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: const TextStyle(
            fontFamily: 'UniquTajawal',
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          shape: const RoundedRectangleBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label),
            const SizedBox(width: 4),
            Transform.translate(
              offset: const Offset(0, -2),
              child: Icon(icon, size: 16),
            ),
          ],
        ),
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
          TextButton.icon(
            onPressed: () => setState(() {
              _search.clear();
              _branch = 'كل الفروع';
              _category = null;
            }),
            icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
            label: const Text('مسح البحث والفلاتر'),
          ),
      ],
    ),
  );
}

// Both themes use the same lettering and button artwork.
const _bannerArt = Image(
  image: AssetImage('assets/images/banners/ivory.png'),
  fit: BoxFit.fill,
  excludeFromSemantics: true,
);

class _DarkMarketBanner extends StatelessWidget {
  const _DarkMarketBanner();

  // Map the artwork's light background to charcoal and its lettering to white.
  static const _facade = ColorFilter.matrix(<double>[
    -1.28,
    0,
    0,
    0,
    303,
    -1.25,
    0,
    0,
    0,
    302,
    -1.27,
    0,
    0,
    0,
    302,
    0,
    0,
    0,
    1,
    0,
  ]);

  // The button fill has red=248 and the lettering red=47. Retain the
  // anti-aliased edges while mapping those endpoints to #62896B and white.
  static const _action = ColorFilter.matrix(<double>[
    -157 / 201,
    0,
    0,
    0,
    98 + 248 * 157 / 201,
    -118 / 201,
    0,
    0,
    0,
    137 + 248 * 118 / 201,
    -148 / 201,
    0,
    0,
    0,
    107 + 248 * 148 / 201,
    0,
    0,
    0,
    1,
    0,
  ]);

  @override
  Widget build(BuildContext context) => const Stack(
    fit: StackFit.expand,
    children: [
      ColorFiltered(colorFilter: _facade, child: _bannerArt),
      ClipRRect(
        clipper: _BannerButtonClipper(),
        child: ColorFiltered(colorFilter: _action, child: _bannerArt),
      ),
    ],
  );
}

class _BannerButtonClipper extends CustomClipper<RRect> {
  const _BannerButtonClipper();

  @override
  RRect getClip(Size size) {
    // Button bounds in the original 724 × 114 artwork.
    final x = size.width / 724;
    final y = size.height / 114;
    return RRect.fromLTRBR(
      29 * x,
      19 * y,
      267 * x,
      95 * y,
      Radius.elliptical(20 * x, 20 * y),
    );
  }

  @override
  bool shouldReclip(_BannerButtonClipper oldClipper) => false;
}
