import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_routes.dart';
import '../models/market_listing.dart';
import 'hamburger_menu.dart';
import 'select_category.dart';

const _background = Color(0xFFF4F7F0);
const _green = Color(0xFF244B35);
const _muted = Color(0xFF546753);
const _paper = Color(0xFFFFFEFA);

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

  static const _branches = [
    'العابدية',
    'الزاهر',
    'العزيزية',
    'الليث',
    'القنفذة',
    'الجموم',
    'أضم',
  ];

  // TODO: Load listings and category IDs from the backend.
  // These frontend fixtures match the four items in the Figma export.
  static const _listings = [
    MarketListing(
      'كتاب Clean Code',
      '١٢٠ ريال',
      'الزاهر',
      'الكتب',
      Icons.menu_book_outlined,
    ),
    MarketListing(
      'حاسبة كاسيو العلمية fx-82MS',
      '٦٠ ريال',
      'العابدية',
      'الأجهزة',
      Icons.calculate_outlined,
      // Demo details supplied in the listing-details Figma export.
      detailTitle:
          'آلة حاسبة علمية من ماركة كاسيو Casio fx-82MS (الجيل الثاني)',
      description: 'آلة حاسبة علمية من كاسيو، مستعملة بكرتونها الأصلي ولم تستخدم ومعها ملحقاتها.',
      pickupLocation: 'العابدية - المحور الأكاديمي',
      sellerName: 'عبدالواحد عمار',
      sellerUniversity: 'جامعة أم القرى',
      sellerPhone: '0549981224',
    ),
    MarketListing(
      'حاسبة روكو الصغيرة',
      '٢٥ ريال',
      'الزاهر',
      'الأجهزة',
      Icons.calculate_outlined,
    ),
    MarketListing(
      'مجموعة أردوينو Uno كاملة',
      '١٥٠ ريال',
      'العابدية',
      'المستلزمات',
      Icons.memory_outlined,
    ),
  ];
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

  List<MarketListing> get _filteredListings {
    final query = _search.text.trim().toLowerCase();
    return _listings
        .where(
          (listing) =>
              (_branch == 'كل الفروع' || listing.branch == _branch) &&
              (_category == null || listing.category == _category) &&
              listing.title.toLowerCase().contains(query),
        )
        .toList();
  }

  String _arabicNumber(int number) {
    const digits = '٠١٢٣٤٥٦٧٨٩';
    return number
        .toString()
        .split('')
        .map((digit) => digits[int.parse(digit)])
        .join();
  }

  Future<void> _selectMoreCategories() async {
    FocusScope.of(context).unfocus();
    final category = await SelectCategory.show(context);
    if (category != null && mounted) setState(() => _category = category);
  }

  @override
  Widget build(BuildContext context) {
    final listings = _filteredListings;
    // TODO: Bundle Inter for the exact Latin typography in the export.
    // Use the app's bundled Tajawal for Arabic while those assets are missing.
    return Theme(
      data: ThemeData(
        brightness: Brightness.light,
        fontFamily: 'UniquTajawal',
        colorScheme: ColorScheme.fromSeed(seedColor: _green),
        scaffoldBackgroundColor: _background,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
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
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: Divider(
                                      height: 9,
                                      thickness: 1,
                                      color: Color(0xFFD2DBCD),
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
                                      const Expanded(
                                        child: Text(
                                          'أحدث الإعلانات',
                                          style: TextStyle(
                                            color: Color(0xFF263E2C),
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${_arabicNumber(listings.length)} إعلانات',
                                        style: const TextStyle(
                                          color: Color(0xFF5C705F),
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
                              child: _buildEmptyState(),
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
                                      _ListingCard(listing: listings[index]),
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
            child: IconButton.filled(
              tooltip: 'فتح القائمة',
              onPressed: () {
                FocusScope.of(context).unfocus();
                HamburgerMenu.show(context);
              },
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFE9EDDF),
                foregroundColor: _green,
                fixedSize: const Size(48, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.menu),
            ),
          ),
        ),
        Semantics(
          label: 'سوق الطلاب',
          header: true,
          child: const Text(
            'Uniqu',
            textScaler: TextScaler.noScaling,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: Color(0xFF21452D),
              fontFamily: 'Roboto',
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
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
                    color: const Color(0xFFFFFDFA),
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,
                    menuPadding: const EdgeInsets.all(3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Color(0xFFD8D9CB)),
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
                      for (final branch in [..._branches, 'كل الفروع'])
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
                                    ? const Color(0xFFE4ECDD)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                branch,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: _green,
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
                        color: const Color(0xFFFFFDFA),
                        border: Border.all(color: const Color(0xFFD8D9CB)),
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
                              style: const TextStyle(
                                color: _green,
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
                            color: _green,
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
    style: const TextStyle(color: Color(0xFF232C24), fontSize: 14),
    decoration: InputDecoration(
      hintText: 'ابحث عن كتاب، حاسبة، أو أي غرض…',
      hintStyle: const TextStyle(color: Color(0xFF586456), fontSize: 14),
      prefixIcon: const Icon(Icons.search, color: _muted, size: 21),
      suffixIcon: _search.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'مسح البحث',
              onPressed: () => setState(_search.clear),
              icon: const Icon(Icons.close, size: 18),
            ),
      filled: true,
      fillColor: const Color(0xFFFFFEFB),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFB8C7B3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _green, width: 1.5),
      ),
    ),
  );

  Widget _buildAddBanner() => Container(
    constraints: const BoxConstraints(minHeight: 57),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFE5EAD8),
      border: Border.all(color: const Color(0xFFD7DFC8)),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Row(
      children: [
        // TODO: Replace this placeholder with the banner artwork from Figma.
        const Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Icon(
              Icons.school_outlined,
              color: Color(0xFF9AAE8B),
              size: 32,
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.of(context).pushNamed(addListingRoute);
          },
          icon: const Icon(Icons.add, size: 22),
          label: const Text('أضف إعلان'),
          style: OutlinedButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            backgroundColor: const Color(0xFFF8FAF3),
            foregroundColor: const Color(0xFF2F4C35),
            minimumSize: const Size(120, 39),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            textStyle: const TextStyle(
              fontFamily: 'UniquTajawal',
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            side: const BorderSide(color: Color(0xFFB8C8AD)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildCategories() {
    final moreSelected = !_tabs.any((tab) => tab.category == _category);
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFD3DECE))),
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
            _categoryButton(
              moreSelected ? _category! : 'المزيد',
              selected: moreSelected,
              onPressed: _selectMoreCategories,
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
            color: selected ? const Color(0xFF345B3D) : Colors.transparent,
            width: 3,
          ),
        ),
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFF36573D),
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

  Widget _buildEmptyState() => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.search_off, color: _muted, size: 36),
        const SizedBox(height: 12),
        const Text(
          'لا توجد إعلانات مطابقة',
          style: TextStyle(color: _green, fontSize: 18),
        ),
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

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.listing});
  final MarketListing listing;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        clipBehavior: Clip.antiAlias,
        color: _paper,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFD6DFD1)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: InkWell(
          onTap: () =>
              Navigator.of(context)
                  .pushNamed(listingDetailsRoute, arguments: listing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // TODO: Display backend listing photos. The export contains only
              // placehold.co URLs, not the actual product images.
              Container(
                height: 115,
                color: const Color(0xFFE9EDDF),
                child: Icon(
                  listing.placeholder,
                  color: const Color(0xFF9AAE8B),
                  size: 40,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Text(
                          listing.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF232C24),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            height: 1.29,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              listing.branch,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ),
                          Text(
                            listing.price,
                            style: const TextStyle(
                              color: Color(0xFF234B30),
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
