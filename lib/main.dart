import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const CocktailApp());
}

// ─── Theme & Colors ────────────────────────────────────────────────────=────────

class AppColors {
  static const gradientStart = Color(0xFFFF4500);
  static const gradientEnd = Color(0xFFFF6F00);
  static const accent = Color(0xFFFFB300);
  static const background = Color(0xFFFFF8F3);
  static const cardDark = Color(0xFF1E1E1E);
  static const textDark = Color(0xFF1A1A1A);
  static const textMuted = Color(0xFF8A8A8A);
}

// ─── Data Model ────────────────────────────────────────────────────────────────

class Cocktail {
  final String id;
  final String name;
  final String? category;
  final String? alcoholic;
  final String? glass;
  final String? instructions;
  final String? imageUrl;
  final Map<String, String> ingredients;

  const Cocktail({
    required this.id,
    required this.name,
    this.category,
    this.alcoholic,
    this.glass,
    this.instructions,
    this.imageUrl,
    required this.ingredients,
  });

  factory Cocktail.fromJson(Map<String, dynamic> json) {
    final ingredients = <String, String>{};
    for (int i = 1; i <= 15; i++) {
      final ingredient = json['strIngredient$i'] as String?;
      final measure = json['strMeasure$i'] as String?;
      if (ingredient != null && ingredient.trim().isNotEmpty) {
        ingredients[ingredient.trim()] = measure?.trim() ?? '';
      }
    }
    return Cocktail(
      id: json['idDrink'] as String,
      name: json['strDrink'] as String,
      category: json['strCategory'] as String?,
      alcoholic: json['strAlcoholic'] as String?,
      glass: json['strGlass'] as String?,
      instructions: json['strInstructions'] as String?,
      imageUrl: json['strDrinkThumb'] as String?,
      ingredients: ingredients,
    );
  }
}

// ─── API ───────────────────────────────────────────────────────────────────────

Future<List<Cocktail>> fetchCocktails(String query) async {
  if (query.trim().isEmpty) return [];
  final uri = Uri.parse(
    'https://www.thecocktaildb.com/api/json/v1/1/search.php?s=${Uri.encodeComponent(query)}',
  );
  final response = await http.get(uri);
  if (response.statusCode != 200) throw Exception('Failed to load cocktails');
  final body = jsonDecode(response.body) as Map<String, dynamic>;
  final drinks = body['drinks'];
  if (drinks == null) return [];
  return (drinks as List<dynamic>)
      .map((e) => Cocktail.fromJson(e as Map<String, dynamic>))
      .toList();
}

/// Fetches all cocktails starting with a given letter using the CocktailDB API
Future<List<Cocktail>> fetchCocktailsByLetter(String letter) async {
  final uri = Uri.parse(
    'https://www.thecocktaildb.com/api/json/v1/1/search.php?f=$letter',
  );
  final response = await http.get(uri);
  if (response.statusCode != 200) throw Exception('Failed to load');
  final body = jsonDecode(response.body) as Map<String, dynamic>;
  final drinks = body['drinks'];
  if (drinks == null) return [];
  return (drinks as List<dynamic>)
      .map((e) => Cocktail.fromJson(e as Map<String, dynamic>))
      .toList();
}

// ─── App Root with Bottom Nav ─────────────────────────────────────────────────

class CocktailApp extends StatelessWidget {
  const CocktailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cocktail Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.gradientStart),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const RootScreen(),
    );
  }
}

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    MenuScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                selected: _currentIndex == 0,
                onTap: () => setState(() => _currentIndex = 0),
              ),
              _NavItem(
                icon: Icons.menu_book_rounded,
                label: 'Menu',
                selected: _currentIndex == 1,
                onTap: () => setState(() => _currentIndex = 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.gradientStart.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.gradientStart : AppColors.textMuted,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.gradientStart : AppColors.textMuted,
                fontSize: 11,
                fontWeight:
                selected ? FontWeight.w800 : FontWeight.w500,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Home Screen ───────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<Cocktail> _cocktails = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasSearched = false;
  bool _searchFocused = false;
  late AnimationController _heroAnimController;
  late Animation<double> _heroFadeAnim;

  @override
  void initState() {
    super.initState();
    _heroAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _heroFadeAnim =
        CurvedAnimation(parent: _heroAnimController, curve: Curves.easeOut);
    _heroAnimController.forward();
    _focusNode.addListener(() {
      setState(() => _searchFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _heroAnimController.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) return;
    _focusNode.unfocus();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _hasSearched = true;
    });
    try {
      final results = await fetchCocktails(query);
      setState(() {
        _cocktails = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeroSection()),
          if (_isLoading)
            const SliverFillRemaining(child: _LoadingView())
          else if (_errorMessage != null)
            SliverFillRemaining(
              child: _StateView(
                message: _errorMessage!,
                icon: Icons.error_outline,
                iconColor: Colors.redAccent,
              ),
            )
          else if (!_hasSearched)
              const SliverFillRemaining(child: _WelcomeView())
            else if (_cocktails.isEmpty)
                const SliverFillRemaining(
                  child: _StateView(
                    message: 'No cocktails found.\nTry a different search term.',
                    icon: Icons.search_off,
                    iconColor: AppColors.textMuted,
                  ),
                )
              else
                _buildGrid(),
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    return FadeTransition(
      opacity: _heroFadeAnim,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.gradientStart, AppColors.gradientEnd],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.local_bar,
                              color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'MIXOLOGY',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            letterSpacing: 3,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_awesome,
                              color: Colors.white, size: 13),
                          const SizedBox(width: 5),
                          Text(
                            _hasSearched && !_isLoading
                                ? '${_cocktails.length} found'
                                : '1000+ recipes',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 28, 24, 4),
                child: Text(
                  'What are you\nmixing tonight?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Text(
                  'Search from thousands of cocktail recipes',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 14,
                  ),
                ),
              ),
              // Search card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gradientStart.withOpacity(0.3),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                  border: Border.all(
                    color: _searchFocused
                        ? AppColors.gradientStart
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 18),
                    Icon(
                      Icons.search_rounded,
                      color: _searchFocused
                          ? AppColors.gradientStart
                          : AppColors.textMuted,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        onSubmitted: _search,
                        textInputAction: TextInputAction.search,
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Margarita, Mojito, Negroni...',
                          hintStyle: TextStyle(
                              color: AppColors.textMuted, fontSize: 15),
                          border: InputBorder.none,
                          contentPadding:
                          EdgeInsets.symmetric(vertical: 18),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _search(_controller.text),
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.gradientStart,
                              AppColors.gradientEnd
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.arrow_forward_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              // Quick pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                child: Row(
                  children: [
                    'Margarita',
                    'Mojito',
                    'Negroni',
                    'Cosmopolitan',
                    'Daiquiri'
                  ]
                      .map((term) => _QuickSearchPill(
                    label: term,
                    onTap: () {
                      _controller.text = term;
                      _search(term);
                    },
                  ))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrid() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _FeaturedCard(
                  cocktail: _cocktails[0],
                  onTap: () => _navigateToDetail(_cocktails[0]),
                ),
              );
            }
            final gridIndex = index - 1;
            final leftIndex = gridIndex * 2 + 1;
            final rightIndex = leftIndex + 1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      child: buildGridItem(context, _cocktails[leftIndex])),
                  const SizedBox(width: 14),
                  Expanded(
                    child: rightIndex < _cocktails.length
                        ? buildGridItem(context, _cocktails[rightIndex])
                        : const SizedBox(),
                  ),
                ],
              ),
            );
          },
          childCount: _cocktails.isEmpty
              ? 0
              : 1 + ((_cocktails.length - 1) / 2).ceil(),
        ),
      ),
    );
  }

  void _navigateToDetail(Cocktail cocktail) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(cocktail: cocktail)),
    );
  }
}

// ─── Menu Screen (A–Z Browse) ──────────────────────────────────────────────────

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final List<String> _alphabet =
  List.generate(26, (i) => String.fromCharCode(65 + i));

  // A-Z browse state
  String _selectedLetter = 'A';
  List<Cocktail> _cocktails = [];
  bool _isLoading = false;
  String? _error;
  final ScrollController _letterScrollController = ScrollController();

  // Search state
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _isSearchActive = false;
  bool _isSearching = false;
  List<Cocktail> _suggestions = [];
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    _loadLetter('A');
    _searchController.addListener(_onSearchChanged);
    _searchFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _letterScrollController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  // Called every time user types — fires live suggestions from 1 char onwards
  void _onSearchChanged() {
    final query = _searchController.text.trim();
    if (query == _lastQuery) return;
    _lastQuery = query;

    if (query.isEmpty) {
      setState(() {
        _isSearchActive = false;
        _suggestions = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearchActive = true;
      _isSearching = true;
    });

    // If 1 letter typed → use the fast letter endpoint
    // If more chars typed → use name search endpoint
    if (query.length == 1 && RegExp(r'^[a-zA-Z]$').hasMatch(query)) {
      fetchCocktailsByLetter(query.toLowerCase()).then((results) {
        if (_searchController.text.trim() == query && mounted) {
          setState(() {
            _suggestions = results;
            _isSearching = false;
          });
        }
      }).catchError((_) {
        if (mounted) setState(() => _isSearching = false);
      });
    } else {
      fetchCocktails(query).then((results) {
        if (_searchController.text.trim() == query && mounted) {
          setState(() {
            _suggestions = results;
            _isSearching = false;
          });
        }
      }).catchError((_) {
        if (mounted) setState(() => _isSearching = false);
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocus.unfocus();
    setState(() {
      _isSearchActive = false;
      _suggestions = [];
      _isSearching = false;
      _lastQuery = '';
    });
  }

  Future<void> _loadLetter(String letter) async {
    setState(() {
      _selectedLetter = letter;
      _isLoading = true;
      _error = null;
      _cocktails = [];
    });
    try {
      final results = await fetchCocktailsByLetter(letter.toLowerCase());
      setState(() {
        _cocktails = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load. Tap to retry.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          if (!_isSearchActive) _buildAlphabetBar(),
          Expanded(
            child: _isSearchActive ? _buildSuggestions() : _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final isFocused = _searchFocus.hasFocus;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.gradientStart, AppColors.gradientEnd],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Title row
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(Icons.menu_book_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'COCKTAIL MENU',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                          letterSpacing: 2.5,
                        ),
                      ),
                      Text(
                        _isSearchActive
                            ? '${_suggestions.length} results'
                            : 'Browse A–Z',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (!_isSearchActive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Text(
                        _isLoading ? '...' : '${_cocktails.length} drinks',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: isFocused
                        ? Colors.white
                        : Colors.white.withOpacity(0.6),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 14),
                    Icon(
                      Icons.search_rounded,
                      color: isFocused
                          ? AppColors.gradientStart
                          : AppColors.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocus,
                        textInputAction: TextInputAction.search,
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: const InputDecoration(
                          hintText:
                          'Type a letter or name...',
                          hintStyle: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          contentPadding:
                          EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    if (_isSearching)
                      const Padding(
                        padding: EdgeInsets.only(right: 14),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.gradientStart,
                          ),
                        ),
                      )
                    else if (_isSearchActive)
                      GestureDetector(
                        onTap: _clearSearch,
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.textMuted.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close_rounded,
                              size: 16, color: AppColors.textMuted),
                        ),
                      )
                    else
                      const SizedBox(width: 14),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Live suggestions list shown while search is active
  Widget _buildSuggestions() {
    if (_isSearching && _suggestions.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
                color: AppColors.gradientStart, strokeWidth: 3),
            SizedBox(height: 14),
            Text('Finding matches...',
                style:
                TextStyle(color: AppColors.textMuted, fontSize: 14)),
          ],
        ),
      );
    }

    if (!_isSearching && _suggestions.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded,
                size: 56,
                color: AppColors.gradientStart.withOpacity(0.25)),
            const SizedBox(height: 14),
            Text(
              'No results for\n"${_searchController.text}"',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: _suggestions.length,
      itemBuilder: (context, index) {
        final cocktail = _suggestions[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _MenuListTile(
            cocktail: cocktail,
            query: _searchController.text.trim(),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => DetailScreen(cocktail: cocktail)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAlphabetBar() {
    return Container(
      color: Colors.white,
      height: 52,
      child: ListView.builder(
        controller: _letterScrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _alphabet.length,
        itemBuilder: (context, i) {
          final letter = _alphabet[i];
          final isSelected = letter == _selectedLetter;
          return GestureDetector(
            onTap: () => _loadLetter(letter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 36,
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                  colors: [
                    AppColors.gradientStart,
                    AppColors.gradientEnd
                  ],
                )
                    : null,
                color: isSelected ? null : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                letter,
                style: TextStyle(
                  color:
                  isSelected ? Colors.white : AppColors.textMuted,
                  fontWeight:
                  isSelected ? FontWeight.w900 : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
                color: AppColors.gradientStart, strokeWidth: 3),
            SizedBox(height: 14),
            Text('Pouring the list...',
                style:
                TextStyle(color: AppColors.textMuted, fontSize: 14)),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: GestureDetector(
          onTap: () => _loadLetter(_selectedLetter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.refresh_rounded,
                  size: 48, color: AppColors.textMuted),
              const SizedBox(height: 12),
              Text(_error!,
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 15)),
            ],
          ),
        ),
      );
    }

    if (_cocktails.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _selectedLetter,
              style: TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.w900,
                color: AppColors.gradientStart.withOpacity(0.15),
                height: 1,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'No cocktails found\nfor this letter',
              textAlign: TextAlign.center,
              style:
              TextStyle(color: AppColors.textMuted, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: _cocktails.length,
      itemBuilder: (context, index) {
        final cocktail = _cocktails[index];
        final isFirst = index == 0;
        final showLetter = isFirst ||
            cocktail.name[0].toUpperCase() !=
                _cocktails[index - 1].name[0].toUpperCase();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showLetter)
              Padding(
                padding: EdgeInsets.only(
                    top: isFirst ? 4 : 20, bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.gradientStart,
                            AppColors.gradientEnd
                          ],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        cocktail.name[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      height: 1,
                      width: 60,
                      color: AppColors.gradientStart.withOpacity(0.2),
                    ),
                  ],
                ),
              ),
            _MenuListTile(
              cocktail: cocktail,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => DetailScreen(cocktail: cocktail)),
              ),
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}

// ─── Highlight Text (bold-orange matched substring) ───────────────────────────

class _HighlightText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle style;
  final TextStyle highlightStyle;

  const _HighlightText({
    required this.text,
    required this.query,
    required this.style,
    required this.highlightStyle,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final matchIndex = lowerText.indexOf(lowerQuery);

    if (matchIndex == -1) {
      return Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
    }

    final before = text.substring(0, matchIndex);
    final match = text.substring(matchIndex, matchIndex + query.length);
    final after = text.substring(matchIndex + query.length);

    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        children: [
          if (before.isNotEmpty) TextSpan(text: before, style: style),
          TextSpan(text: match, style: highlightStyle),
          if (after.isNotEmpty) TextSpan(text: after, style: style),
        ],
      ),
    );
  }
}

// ─── Menu List Tile ────────────────────────────────────────────────────────────

class _MenuListTile extends StatelessWidget {
  final Cocktail cocktail;
  final VoidCallback onTap;
  final String query;

  const _MenuListTile({
    required this.cocktail,
    required this.onTap,
    this.query = '',
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: cocktail.imageUrl != null
                  ? Image.network(
                cocktail.imageUrl!,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 80,
                  height: 80,
                  color: AppColors.cardDark,
                  child: const Icon(Icons.local_bar,
                      color: Colors.white54, size: 28),
                ),
              )
                  : Container(
                width: 80,
                height: 80,
                color: AppColors.cardDark,
                child: const Icon(Icons.local_bar,
                    color: Colors.white54, size: 28),
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HighlightText(
                    text: cocktail.name,
                    query: query,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                    highlightStyle: const TextStyle(
                      color: AppColors.gradientStart,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (cocktail.category != null) ...[
                        Text(
                          cocktail.category!,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                            width: 3,
                            height: 3,
                            decoration: const BoxDecoration(
                              color: AppColors.textMuted,
                              shape: BoxShape.circle,
                            )),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        '${cocktail.ingredients.length} ingr.',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (cocktail.alcoholic != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: cocktail.alcoholic == 'Alcoholic'
                            ? AppColors.gradientStart.withOpacity(0.1)
                            : Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        cocktail.alcoholic!.toUpperCase(),
                        style: TextStyle(
                          color: cocktail.alcoholic == 'Alcoholic'
                              ? AppColors.gradientStart
                              : Colors.green[700],
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Arrow
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: AppColors.textMuted.withOpacity(0.5)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Quick Search Pill ─────────────────────────────────────────────────────────

class _QuickSearchPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickSearchPill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.4)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// ─── Featured Card ─────────────────────────────────────────────────────────────

class _FeaturedCard extends StatelessWidget {
  final Cocktail cocktail;
  final VoidCallback onTap;
  const _FeaturedCard({required this.cocktail, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.gradientStart.withOpacity(0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 1.0,
                    child: cocktail.imageUrl != null
                        ? Image.network(
                      cocktail.imageUrl!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          Container(color: AppColors.cardDark),
                    )
                        : Container(color: AppColors.cardDark),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded,
                              size: 12, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'TOP PICK',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child:
                    _IngredientBadge(count: cocktail.ingredients.length),
                  ),
                ],
              ),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.gradientStart, AppColors.gradientEnd],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (cocktail.alcoholic != null)
                            Text(
                              cocktail.alcoholic!.toUpperCase(),
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.75),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2,
                              ),
                            ),
                          const SizedBox(height: 2),
                          Text(
                            cocktail.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                          if (cocktail.category != null)
                            Text(
                              cocktail.category!,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                    _IngredientBadge(count: cocktail.ingredients.length),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Grid Item Builder ─────────────────────────────────────────────────────────

Widget buildGridItem(BuildContext context, Cocktail cocktail) {
  return GestureDetector(
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(cocktail: cocktail)),
    ),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.gradientStart.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.0,
                  child: cocktail.imageUrl != null
                      ? Image.network(
                    cocktail.imageUrl!,
                    fit: BoxFit.cover,
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        color: const Color(0xFFF5F5F5),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accent,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) =>
                        Container(color: AppColors.cardDark),
                  )
                      : Container(color: AppColors.cardDark),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child:
                  _IngredientBadge(count: cocktail.ingredients.length),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (cocktail.alcoholic != null)
                    Text(
                      cocktail.alcoholic!.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.gradientStart,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    cocktail.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ─── Ingredient Badge ──────────────────────────────────────────────────────────

class _IngredientBadge extends StatelessWidget {
  final int count;
  const _IngredientBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Text(
        '$count ingr.',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ─── Loading View ──────────────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
              color: AppColors.gradientStart, strokeWidth: 3),
          SizedBox(height: 16),
          Text(
            'Shaking things up...',
            style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 15,
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// ─── Welcome View ──────────────────────────────────────────────────────────────

class _WelcomeView extends StatelessWidget {
  const _WelcomeView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.gradientStart, AppColors.gradientEnd],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(Icons.local_bar_rounded,
                color: Colors.white, size: 44),
          ),
          const SizedBox(height: 20),
          const Text(
            'Discover your next\nfavourite cocktail',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Search above or browse the Menu tab A–Z',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

// ─── State View ────────────────────────────────────────────────────────────────

class _StateView extends StatelessWidget {
  final String message;
  final IconData icon;
  final Color iconColor;

  const _StateView({
    required this.message,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: iconColor),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 16, color: AppColors.textMuted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

// ─── Detail Screen ─────────────────────────────────────────────────────────────

class DetailScreen extends StatelessWidget {
  final Cocktail cocktail;
  const DetailScreen({super.key, required this.cocktail});

  List<MapEntry<String, String>> getIngredients() =>
      cocktail.ingredients.entries.toList();

  @override
  Widget build(BuildContext context) {
    final ingredients = getIngredients();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: AppColors.gradientStart,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                cocktail.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  shadows: [Shadow(color: Colors.black45, blurRadius: 8)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (cocktail.imageUrl != null)
                    Image.network(
                      cocktail.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: AppColors.cardDark),
                    )
                  else
                    Container(color: AppColors.cardDark),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xAA000000)],
                        stops: [0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (cocktail.alcoholic != null)
                        _DetailChip(
                          label: cocktail.alcoholic!,
                          color: cocktail.alcoholic == 'Alcoholic'
                              ? AppColors.gradientStart
                              : Colors.green,
                        ),
                      if (cocktail.category != null)
                        _DetailChip(
                            label: cocktail.category!,
                            color: Colors.indigo),
                      if (cocktail.glass != null)
                        _DetailChip(
                            label: cocktail.glass!, color: Colors.teal),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const _SectionTitle(
                      title: 'Ingredients',
                      icon: Icons.kitchen_outlined),
                  const SizedBox(height: 10),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: ingredients.isEmpty
                        ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No ingredients available.'),
                    )
                        : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: ingredients.length,
                      separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 56),
                      itemBuilder: (_, i) {
                        final entry = ingredients[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.gradientStart
                                .withOpacity(0.1),
                            child: const Icon(Icons.local_bar,
                                size: 16,
                                color: AppColors.gradientStart),
                          ),
                          title: Text(entry.key,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14)),
                          trailing: entry.value.isNotEmpty
                              ? Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.accent
                                  .withOpacity(0.12),
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                            child: Text(
                              entry.value,
                              style: const TextStyle(
                                color: AppColors.gradientEnd,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                              : null,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 28),
                  const _SectionTitle(
                      title: 'Instructions',
                      icon: Icons.format_list_numbered),
                  const SizedBox(height: 10),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        cocktail.instructions ??
                            'No instructions available.',
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.8,
                          color: Color(0xFF3A3A3A),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.gradientStart),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.textDark,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _DetailChip extends StatelessWidget {
  final String label;
  final Color color;
  const _DetailChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}