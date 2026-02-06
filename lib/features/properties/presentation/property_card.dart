import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../provider.dart';
import '../data/property_model.dart';
// If I use the model directly, I need to stick to Property object.
// But the home.dart implementation used Map<String, dynamic>.
// I should refactor to use Property object primarily, but support Map if needed for Favorites compatibility 
// (assuming FavoritesProvider stores Maps, which we should check. Provider.dart typically uses simple structures).
// For now, I'll adapt to take Property object as inputs.

class PropertyCard extends StatelessWidget {
  final Property property;

  const PropertyCard({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Map Property to Map format or use fields directly
    // Using fields directly is cleaner.
    
    return GestureDetector(
        onTap: () {
             // Assuming named route "/detail" exists and accepts arguments
             // For now passing a Map representation for compatibility if that's what detail expects
             // But ideally pass Property object.
             // Let's pass the object itself or map. Home passed map.
             // Let's convert to map to be safe with existing detail implementation (if any)
             // or simply update detail later.
             Navigator.pushNamed(context, "/detail", arguments: _propertyToMap(property));
        },
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.03) : Colors.white,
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
              // Image
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 1.5,
                      child: Image.network(
                        property.images.isNotEmpty ? property.images.first : 'https://via.placeholder.com/300',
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
                      child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white.withOpacity(0.1)),
                          ),
                          child: Text(
                            "${property.price} ${property.currency}/мес",
                            style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13
                            ),
                          ),
                      ),
                    ),
                    // Favorite Button
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Consumer<FavoritesProvider>(
                        builder: (context, favorites, child) {
                          final itemMap = _propertyToMap(property);
                          // Convert dynamic values to String for FavoritesProvider if it expects Map<String,String>
                          final itemStringMap = itemMap.map((k, v) => MapEntry(k, v.toString()));
                          
                          final isFavorite = favorites.isFavorite(itemStringMap);
                          return GestureDetector(
                            onTap: () => favorites.toggleFavorite(itemStringMap),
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
                  ],
                ),
              ),
              
              // Info
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface, letterSpacing: -0.3
                      ),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 16, color: cs.onSurface.withOpacity(0.5)),
                        const SizedBox(width: 4),
                        Expanded(
                            child: Text(
                                "${property.city}, ${property.address}",
                                style: TextStyle(color: cs.onSurface.withOpacity(0.5), fontSize: 14, fontWeight: FontWeight.w500),
                                maxLines: 1, overflow: TextOverflow.ellipsis
                            )
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildChip(Icons.bed_outlined, "${property.rooms} комн", cs),
                        const SizedBox(width: 10),
                        _buildChip(Icons.square_foot, "${property.area} м²", cs),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
    );
  }

  Widget _buildChip(IconData icon, String label, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cs.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cs.primary.withOpacity(0.1), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: cs.primary),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface, fontSize: 13)),
        ],
      ),
    );
  }

  // Helper from home.dart
  Map<String, dynamic> _propertyToMap(Property p) {
    return {
      'id': p.id,
      'title': p.title,
      'description': p.description,
      'price': '${p.price} ${p.currency}/мес', // Adjusted to use currency field
      'location': '${p.city}, ${p.address}', // Adjusted
      'image': p.images.isNotEmpty ? p.images.first : 'https://via.placeholder.com/300',
      'rooms': p.rooms.toString(),
      'area': '${p.area} м²',
      'type': p.type,
      // 'amenities': p.amenities, 
      'ownerId': p.ownerId,
    };
  }
}
