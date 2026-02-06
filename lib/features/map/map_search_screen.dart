import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../properties/presentation/properties_provider.dart';
import '../properties/data/property_model.dart';
import '../../property_detail.dart';
import 'package:geolocator/geolocator.dart';

class MapSearchScreen extends StatefulWidget {
  const MapSearchScreen({super.key});

  @override
  State<MapSearchScreen> createState() => _MapSearchScreenState();
}

class _MapSearchScreenState extends State<MapSearchScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  bool _isLoading = true;
  LatLng _initialPosition = const LatLng(51.1694, 71.4491); // Astana

  // Helper to convert Property to Map
  Map<String, dynamic> _propertyToMap(Property p) {
    return {
      'id': p.id,
      '_id': p.id,
      'title': p.title,
      'description': p.description,
      'price': '${p.price} ₸/мес', // Format price
      'location': '${p.city}, ${p.address}',
      'image': p.images.isNotEmpty ? p.images.first : 'https://via.placeholder.com/300',
      'rooms': p.rooms.toString(),
      'area': '${p.area} м²',
      'type': p.type,
      'amenities': p.amenities,
      'ownerId': p.ownerData ?? p.ownerId,
    };
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _initialPosition = LatLng(position.latitude, position.longitude);
        });
        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(_initialPosition, 12),
        );
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
    }
  }

  Future<void> _loadData() async {
    final provider = context.read<PropertiesProvider>();
    if (provider.properties.isEmpty) {
      await provider.fetchProperties();
    }
    _createMarkers();
    setState(() => _isLoading = false);
  }

  Future<void> _createMarkers() async {
    final provider = context.read<PropertiesProvider>();
    final Set<Marker> markers = {};

    for (var property in provider.properties) {
      if (property.coordinates != null) {
        final lat = property.coordinates!['lat'];
        final lng = property.coordinates!['lng'];
        
        if (lat != null && lng != null) {
          // Create a custom marker with price if possible (requires bitmap generation)
          // For now using standard marker with title
          
          markers.add(
            Marker(
              markerId: MarkerId(property.id),
              position: LatLng(lat, lng),
              infoWindow: InfoWindow(
                title: '${property.price} ${property.currency ?? "₸"}',
                snippet: '${property.roomCountText}, ${property.area} м², ${property.title}',
                onTap: () {
                   Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PropertyDetailScreen(
                        property: _propertyToMap(property),
                      ),
                    ),
                  );
                },
              ),
              onTap: () {
                 // Could show a bottom sheet here instead of rely on info window
                 _showPropertyPreview(property);
              }
            ),
          );
        }
      }
    }

    setState(() {
      _markers.clear();
      _markers.addAll(markers);
    });
  }
  
  void _showPropertyPreview(Property property) {
     showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
           margin: const EdgeInsets.all(16),
           decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(blurRadius: 10, color: Colors.black12)]
           ),
           child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                 if (property.images.isNotEmpty)
                    ClipRRect(
                       borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                       child: Image.network(
                          property.images.first,
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => 
                             Container(height: 150, color: Colors.grey[300], child: const Icon(Icons.broken_image)),
                       ),
                    ),
                 Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                          Row(
                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                             children: [
                                Text('${property.price} ${property.currency ?? "₸"}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
                                Container(
                                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                   decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                   child: Text(property.rentalType == 'daily' ? 'Посуточно' : 'Долгосрочно', style: const TextStyle(fontSize: 12, color: Colors.blue)),
                                )
                             ],
                          ),
                          const SizedBox(height: 8),
                          Text(property.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Text(property.address, style: TextStyle(color: Colors.grey[600], fontSize: 13), maxLines: 1),
                          const SizedBox(height: 16),
                          SizedBox(
                             width: double.infinity,
                             child: ElevatedButton(
                                onPressed: () {
                                   Navigator.pop(context);
                                   Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                         builder: (context) => PropertyDetailScreen(
                                           property: _propertyToMap(property),
                                         ),
                                      ),
                                   );
                                },
                                style: ElevatedButton.styleFrom(
                                   backgroundColor: Colors.blue,
                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                   foregroundColor: Colors.white
                                ),
                                child: const Text('Подробнее'),
                             ),
                          )
                       ],
                    ),
                 )
              ],
           ),
        ),
     );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: (controller) => _mapController = controller,
            initialCameraPosition: CameraPosition(
              target: _initialPosition,
              zoom: 12,
            ),
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),
          
          // Custom Back Button
          Positioned(
             top: MediaQuery.of(context).padding.top + 10,
             left: 16,
             child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                   icon: const Icon(Icons.arrow_back, color: Colors.black),
                   onPressed: () => Navigator.pop(context),
                ),
             )
          ),

          // Loading Indicator
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
            
          // Helper Text if no markers
          if (!_isLoading && _markers.isEmpty)
             Positioned(
                top: 100,
                left: 20,
                right: 20,
                child: Container(
                   padding: const EdgeInsets.all(12),
                   decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)]),
                   child: const Text('Нет объявлений с координатами на карте', textAlign: TextAlign.center),
                )
             )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _getCurrentLocation,
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
        child: const Icon(Icons.my_location),
      ),
    );
  }
}

// Extension helper for property model if needed
extension PropertyHelpers on Property {
   String get roomCountText => rooms != null ? '$rooms-комн.' : '';
}
