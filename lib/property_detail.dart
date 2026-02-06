import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'features/chat/presentation/chat_provider.dart';
import 'provider.dart';

class PropertyDetailScreen extends StatefulWidget {
  final Map<String, dynamic> property;
  const PropertyDetailScreen({super.key, required this.property});

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  // bool isFavorite = false; // Removed local state

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favoritesProvider = context.watch<FavoritesProvider>();
    final isFavorite = favoritesProvider.isFavorite(widget.property);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 350,
            pinned: true,
            backgroundColor: cs.surface,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: isDark
                    ? Colors.black.withOpacity(0.5)
                    : Colors.white.withOpacity(0.9),
                child: IconButton(
                  icon: Icon(Icons.arrow_back_ios_new, size: 18, color: cs.onSurface),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: isDark
                      ? Colors.black.withOpacity(0.5)
                      : Colors.white.withOpacity(0.9),
                  child: IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : cs.onSurface,
                      size: 20,
                    ),
                    onPressed: () => favoritesProvider.toggleFavorite(widget.property),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: widget.property["title"]!,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      widget.property["image"]!,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              color: isDark ? cs.surface : const Color(0xFFF8F9FA),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? cs.surfaceContainerHighest : Colors.white,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.property["title"]!,
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                "Доступно",
                                style: TextStyle(
                                  color: cs.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.location_on,
                                size: 18, color: cs.primary),
                            const SizedBox(width: 4),
                            Text(
                              widget.property["location"] ?? "Астана",
                              style: TextStyle(
                                fontSize: 15,
                                color: cs.onSurface.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            _buildFeatureCard(
                              Icons.bed_outlined,
                              "${widget.property["rooms"] ?? "2"} комн",
                              cs,
                              isDark,
                            ),
                            const SizedBox(width: 12),
                            _buildFeatureCard(
                              Icons.square_foot,
                              widget.property["area"] ?? "65 м²",
                              cs,
                              isDark,
                            ),
                            const SizedBox(width: 12),
                            _buildFeatureCard(
                              Icons.bathtub_outlined,
                              "2 ванны",
                              cs,
                              isDark,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Divider(color: cs.outline.withOpacity(0.2)),
                        const SizedBox(height: 24),
                        Text(
                          "Описание",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.property["description"] ?? "Нет описания",
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.6,
                            color: cs.onSurface.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Divider(color: cs.outline.withOpacity(0.2)),
                        const SizedBox(height: 24),
                        Text(
                          "Удобства",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildAmenitiesList(cs),
                        const SizedBox(height: 24),
                        Divider(color: cs.outline.withOpacity(0.2)),
                        const SizedBox(height: 24),
                        _buildOwnerSection(cs),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? cs.surfaceContainerHighest : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Цена",
                    style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurface.withOpacity(0.6),
                    ),
                  ),
                  Text(
                    widget.property["price"]!,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: cs.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    _showContactBottomSheet(context, cs);
                  },
                  icon: const Icon(Icons.call),
                  label: const Text(
                    "Связаться",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
      IconData icon, String label, ColorScheme cs, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? cs.surface : cs.primaryContainer.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: cs.primary, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmenityChip(IconData icon, String label, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: cs.primary),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  void _showContactBottomSheet(BuildContext context, ColorScheme cs) {
    // Extract owner data from property
    final owner = widget.property['ownerId'];
    final ownerName = owner is Map ? (owner['fullName'] ?? 'Владелец') : 'Владелец';
    final ownerRole = owner is Map ? (owner['role'] ?? 'landlord') : 'landlord';
    final phone = owner is Map ? (owner['phone'] ?? '') : '';
    final whatsapp = owner is Map ? (owner['whatsapp'] ?? phone) : '';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outline.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Связаться с владельцем",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              ownerName,
              style: TextStyle(
                fontSize: 15,
                color: cs.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 24),
            
            // Call Button
            if (phone.isNotEmpty)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: cs.primaryContainer,
                  child: Icon(Icons.call, color: cs.primary),
                ),
                title: const Text("Позвонить"),
                subtitle: Text(phone),
                trailing: Icon(Icons.arrow_forward_ios, size: 16, color: cs.outline),
                onTap: () async {
                  final uri = Uri.parse('tel:$phone');
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri);
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Не удалось открыть номер')),
                      );
                    }
                  }
                },
              ),
            if (phone.isNotEmpty) const SizedBox(height: 8),
            
            // WhatsApp Button
            if (whatsapp.isNotEmpty)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.green.withOpacity(0.1),
                  child: const Icon(Icons.chat, color: Colors.green),
                ),
                title: const Text("WhatsApp"),
                subtitle: Text(whatsapp),
                trailing: Icon(Icons.arrow_forward_ios, size: 16, color: cs.outline),
                onTap: () async {
                  // Remove all non-numeric characters
                  final cleanNumber = whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
                  final uri = Uri.parse('https://wa.me/$cleanNumber');
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Не удалось открыть WhatsApp')),
                      );
                    }
                  }
                },
              ),
            if (whatsapp.isNotEmpty) const SizedBox(height: 8),
            
            // Chat Button
            ListTile(
              leading: CircleAvatar(
                backgroundColor: cs.primary.withOpacity(0.1),
                child: Icon(Icons.message, color: cs.primary),
              ),
              title: const Text("Сообщение"),
              subtitle: const Text("Начать чат в приложении"),
              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: cs.outline),
              onTap: () {
                Navigator.pop(context);
                _startChat(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Helper method to build amenities list from actual property data
  Widget _buildAmenitiesList(ColorScheme cs) {
    final amenities = widget.property['amenities'];
    
    if (amenities == null || (amenities is List && amenities.isEmpty)) {
      return Text(
        'Информация об удобствах отсутствует',
        style: TextStyle(
          fontSize: 14,
          color: cs.onSurface.withOpacity(0.5),
        ),
      );
    }

    final amenitiesList = amenities is List ? amenities : [];
    
    // Map of amenity names to icons
    final Map<String, IconData> amenityIcons = {
      'Wi-Fi': Icons.wifi,
      'wifi': Icons.wifi,
      'Интернет': Icons.wifi,
      'Парковка': Icons.local_parking,
      'parking': Icons.local_parking,
      'Охрана': Icons.security,
      'security': Icons.security,
      'Лифт': Icons.elevator,
      'elevator': Icons.elevator,
      'Кондиционер': Icons.ac_unit,
      'ac': Icons.ac_unit,
      'Мебель': Icons.chair,
      'furniture': Icons.chair,
      'Кухня': Icons.kitchen,
      'kitchen': Icons.kitchen,
      'Балкон': Icons.balcony,
      'balcony': Icons.balcony,
      'Телевизор': Icons.tv,
      'tv': Icons.tv,
      'Стиральная машина': Icons.local_laundry_service,
      'washing_machine': Icons.local_laundry_service,
      'Холодильник': Icons.kitchen,
      'refrigerator': Icons.kitchen,
      'Бассейн': Icons.pool,
      'pool': Icons.pool,
      'Спортзал': Icons.fitness_center,
      'gym': Icons.fitness_center,
      'Детская площадка': Icons.child_care,
      'playground': Icons.child_care,
    };

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: amenitiesList.map((amenity) {
        final amenityStr = amenity.toString();
        final icon = amenityIcons[amenityStr] ?? Icons.check_circle;
        return _buildAmenityChip(icon, amenityStr, cs);
      }).toList(),
    );
  }

  // Helper method to build owner section with real data
  Widget _buildOwnerSection(ColorScheme cs) {
    final owner = widget.property['ownerId'];
    final ownerName = owner is Map ? (owner['fullName'] ?? 'Владелец') : 'Владелец';
    final ownerRole = owner is Map ? (owner['role'] ?? 'landlord') : 'landlord';

    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: cs.primaryContainer,
          child: Icon(Icons.person, color: cs.primary, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ownerName,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ownerRole == 'admin' ? 'Администратор' : (ownerRole == 'landlord' ? 'Арендодатель' : 'Пользователь'),
                style: TextStyle(
                  fontSize: 13,
                  color: cs.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => _showContactBottomSheet(context, cs),
          icon: Icon(Icons.message_outlined, color: cs.primary),
          style: IconButton.styleFrom(
            backgroundColor: cs.primaryContainer,
          ),
        ),
      ],
    );
  }

  Future<void> _startChat(BuildContext context) async {
    final chatProvider = context.read<ChatProvider>();
    
    // Save ScaffoldMessenger before async operation
    final messenger = ScaffoldMessenger.of(context);
    
    try {
      final propertyId = widget.property['_id'] ?? widget.property['id'];
      if (propertyId == null) {
        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(content: Text('Ошибка: ID объявления не найден')),
        );
        return;
      }

      final chat = await chatProvider.createOrGetChat(propertyId);
      
      if (!mounted) return;
      Navigator.pushNamed(
        context,
        '/chat_detail',
        arguments: chat,
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Ошибка создания чата: ${e.toString()}')),
      );
    }
  }
}