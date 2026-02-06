// home.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/properties/presentation/properties_provider.dart';
import 'features/properties/data/property_model.dart';
import 'provider.dart';
// import 'add_property.dart'; // Using named route instead
import 'features/properties/presentation/filter_screen.dart';
import 'features/map/map_search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final searchCtrl = TextEditingController();
  String query = "";
  int _currentIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    // Fetch properties on init
    Future.microtask(() => context.read<PropertiesProvider>().fetchProperties());
  }

  @override
  void dispose() {
    _animationController.dispose();
    searchCtrl.dispose();
    super.dispose();
  }

  void _onAddProperty() {
    final auth = context.read<AuthProvider>();
    if (auth.isAuthenticated) {
      Navigator.pushNamed(context, '/add_property');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пожалуйста, войдите в систему, чтобы добавить объявление')),
      );
    }
  }

  // Helper to convert Property model to Map for UI compatibility
  Map<String, dynamic> _propertyToMap(Property p) {
    return {
      'id': p.id,
      'title': p.title,
      'description': p.description,
      'price': '${p.price} ₸/мес',
      'location': '${p.location}, ${p.address}',
      'image': p.images.isNotEmpty ? p.images.first : 'https://via.placeholder.com/300',
      'rooms': p.rooms.toString(),
      'area': '${p.area} м²',
      'type': p.type,
      'amenities': p.amenities, // List<String>
      'ownerId': p.ownerData ?? p.ownerId,
    };
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authProvider = context.watch<AuthProvider>();
    final themeProvider = Provider.of<ThemeProvider>(context); // Keep listening to theme
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final propertiesProvider = context.watch<PropertiesProvider>();

    // Filter properties locally for search
    final allProperties = propertiesProvider.properties;
    final filteredProperties = allProperties.where((p) {
      final titleMatch = p.title.toLowerCase().contains(query.toLowerCase());
      final locationMatch = p.location.toLowerCase().contains(query.toLowerCase());
      return titleMatch || locationMatch;
    }).toList();

    // Convert to Maps for UI
    final displayedProperties = filteredProperties.map(_propertyToMap).toList();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFFAFAFA),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: RefreshIndicator(
          onRefresh: () async {
            await context.read<PropertiesProvider>().fetchProperties();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Обновлено'),
                  duration: Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          child: CustomScrollView(
            slivers: [
              // Минималистичный AppBar (Roof Effect)
              SliverAppBar(
                expandedHeight: 120,
                floating: true,
                pinned: true,
                elevation: 0,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: false,
                  titlePadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  title: Row(
                    children: [
                      Text(
                        "RentEase",
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Map Toggle Button (Placeholder for now)
                        IconButton(
                          icon: const Icon(Icons.map_outlined),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const MapSearchScreen()),
                            );
                          },
                        ),
                        IconButton(
                            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                            onPressed: themeProvider.toggleTheme,
                        ),
                      ],
                    ),
                  )
                ],
              ),
              
              // Поисковая строка
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: searchCtrl,
                            onChanged: (v) => setState(() => query = v),
                            decoration: InputDecoration(
                              hintText: "Поиск по городу, ЖК...",
                              prefixIcon: Icon(Icons.search, color: Theme.of(context).colorScheme.primary),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () {
                            Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const FilterScreen()),
                            );
                        },
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.tune, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // "Featured" / "Recent" Section Header (New)
              if (query.isEmpty)
                SliverToBoxAdapter(
                    child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        child: Text(
                            "Новые предложения",
                            style: Theme.of(context).textTheme.titleLarge,
                        ),
                    ),
                ),
              
              // Список карточек
               if (propertiesProvider.isLoading)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
               else if (propertiesProvider.errorMessage != null)
                  SliverFillRemaining(
                    child: Center(child: Text('Ошибка: ${propertiesProvider.errorMessage}')),
                  )
               else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
                    sliver: _currentIndex == 0 
                        ? _buildPropertiesList(displayedProperties, cs, isDark, context)
                        : _buildFavoritesList(favoritesProvider, cs, isDark, context),
                  ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(cs),
      bottomNavigationBar: _buildBottomNavigationBar(cs, isDark),
    );
  }

  Widget _buildPropertiesList(List<Map<String, dynamic>> properties, ColorScheme cs, bool isDark, BuildContext context) {
    if (properties.isEmpty) {
        return SliverToBoxAdapter(
            child: Center(
                child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text("Нет доступных объявлений", style: TextStyle(color: cs.onSurface.withOpacity(0.5))),
                )
            )
        );
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) => Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: _buildPropertyCard(properties[i], cs, isDark, context, i),
        ),
        childCount: properties.length,
      ),
    );
  }

  Widget _buildFavoritesList(FavoritesProvider favoritesProvider, ColorScheme cs, bool isDark, BuildContext context) {
    // Note: Favorites might need migration to Map<String, dynamic> if strict typing was used, 
    // but dart Maps are flexible. 
    // We assume favoritesProvider stores Maps compatible with _buildPropertyCard
    final favorites = favoritesProvider.favorites;
    
    if (favorites.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.favorite_border, size: 64, color: cs.onSurface.withOpacity(0.3)),
              const SizedBox(height: 16),
              Text(
                "Нет избранных объявлений",
                style: TextStyle(
                  fontSize: 18,
                  color: cs.onSurface.withOpacity(0.5),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Добавляйте объявления в избранное,\nнажимая на сердечко",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: cs.onSurface.withOpacity(0.4),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) => Padding(
          padding: const EdgeInsets.only(bottom: 20),
          // Ensure favorite item is cast to Map<String, dynamic> if needed
          child: _buildPropertyCard(favorites[i] as Map<String, dynamic>, cs, isDark, context, i),
        ),
        childCount: favorites.length,
      ),
    );
  }

  Widget _buildFloatingActionButton(ColorScheme cs) {
    return ScaleTransition(
      scale: _fadeAnimation,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: cs.primary.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          backgroundColor: cs.primary,
          elevation: 0,
          onPressed: _onAddProperty, 
          icon: const Icon(Icons.add, color: Colors.white, size: 22),
          label: const Text(
            "Добавить",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar(ColorScheme cs, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_rounded, "Главная", 0, cs),
              _buildNavItem(Icons.favorite_border, "Избранное", 1, cs),
              _buildNavItem(Icons.chat_bubble_outline, "Чаты", 2, cs),
              _buildNavItem(Icons.person_outline, "Профиль", 3, cs),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index, ColorScheme cs) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        if (index == 2) {
           Navigator.pushNamed(context, "/chats");
        } else if (index == 3) {
          // Profile button
          final authProvider = context.read<AuthProvider>();
          if (authProvider.isAuthenticated) {
            Navigator.pushNamed(context, "/profile");
          } else {
            Navigator.pushNamed(context, "/login");
          }
        } else {
          setState(() => _currentIndex = index);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? cs.primary.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? cs.primary : cs.onSurface.withOpacity(0.5),
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? cs.primary : cs.onSurface.withOpacity(0.5),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    required ColorScheme cs,
    required bool isDark,
  }) {
    return ScaleTransition(
      scale: _fadeAnimation,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: cs.onSurface.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
        ),
        child: IconButton(
          icon: Icon(icon, size: 20, color: cs.onSurface.withOpacity(0.7)),
          onPressed: onPressed,
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildPropertyCard(Map<String, dynamic> item, ColorScheme cs, bool isDark, BuildContext context, int index) {
    // Cast item to friendly Map type for FavoritesProvider if necessary
    // Assuming favorites provider can handle this map
    
    return ScaleTransition(
      scale: Tween<double>(begin: 0.9, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(0.1 * index, 1.0, curve: Curves.easeOutBack),
        ),
      ),
      child: GestureDetector(
        onTap: () {
             // Navigate to property detail. Using named route usually, but here passing arguments directly
             // Or using the class directly if route not set up for arguments
             // Assuming property_detail.dart is imported and has PropertyDetailScreen
             // Navigator.pushNamed(context, "/detail", arguments: item);
             // We can use direct push because we didn't set up /detail route with arguments generator in main.dart yet (or maybe we did?)
             // Let's use pushNamed and later ensure main.dart handles it, or use MaterialPageRoute here.
             // Given I am rewriting main.dart next, let's use pushNamed.
             Navigator.pushNamed(context, "/detail", arguments: item);
        },
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(0.03)
                : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: cs.onSurface.withOpacity(0.08),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Изображение
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 1.5,
                      child: Image.network(
                        item["image"]!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: cs.primary.withOpacity(0.1),
                            child: Icon(Icons.home, color: cs.primary, size: 50),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      top: 16,
                      left: 16,
                      child: ScaleTransition(
                        scale: _fadeAnimation,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            item["price"]!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Кнопка избранного
                    Positioned(
                      top: 16,
                      right: 16,
                      child: ScaleTransition(
                        scale: _fadeAnimation,
                        child: Consumer<FavoritesProvider>(
                          builder: (context, favorites, child) {
                            // Cast item to Map<String, String> if provider is strict
                            // It seems FavoritesProvider in provider.dart uses Map<String, String>.
                            // We construct a Map<String, String> wrapper or cast 
                            final itemStringMap = item.map((k, v) => MapEntry(k, v.toString()));
                            final isFavorite = favorites.isFavorite(itemStringMap);
                            return GestureDetector(
                              onTap: () {
                                favorites.toggleFavorite(itemStringMap);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.7),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isFavorite ? Icons.favorite : Icons.favorite_border,
                                  color: isFavorite ? Colors.red : Colors.white,
                                  size: 20,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Информация
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item["title"]!,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: cs.onSurface.withOpacity(0.5),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item["location"]!,
                          style: TextStyle(
                            color: cs.onSurface.withOpacity(0.5),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildChip(Icons.bed_outlined, "${item["rooms"]} комн", cs),
                        const SizedBox(width: 10),
                        _buildChip(Icons.square_foot, item["area"]!, cs),
                      ],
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

  Widget _buildChip(IconData icon, String label, ColorScheme cs) {
    return ScaleTransition(
      scale: _fadeAnimation,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: cs.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: cs.primary.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: cs.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
