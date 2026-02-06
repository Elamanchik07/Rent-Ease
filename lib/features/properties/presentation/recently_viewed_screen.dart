import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'properties_provider.dart';
import '../data/property_model.dart';
import 'property_card.dart';

class RecentlyViewedScreen extends StatefulWidget {
  const RecentlyViewedScreen({super.key});

  @override
  State<RecentlyViewedScreen> createState() => _RecentlyViewedScreenState();
}

class _RecentlyViewedScreenState extends State<RecentlyViewedScreen> {
  bool _isLoading = true;
  List<Property> _properties = [];

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    final props = await context.read<PropertiesProvider>().fetchRecentlyViewed();
    if (mounted) {
      setState(() {
        _properties = props;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Недавно просмотренные")),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _properties.isEmpty
          ? const Center(child: Text("История просмотров пуста"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _properties.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: PropertyCard(property: _properties[index]),
                );
              },
            ),
    );
  }
}
