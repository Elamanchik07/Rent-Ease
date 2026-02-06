import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'properties_provider.dart';
import 'package:intl/intl.dart';

class SavedSearchesScreen extends StatefulWidget {
  const SavedSearchesScreen({super.key});

  @override
  State<SavedSearchesScreen> createState() => _SavedSearchesScreenState();
}

class _SavedSearchesScreenState extends State<SavedSearchesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => 
        context.read<PropertiesProvider>().fetchSavedSearches());
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("Сохранённые поиски"),
      ),
      body: Consumer<PropertiesProvider>(
        builder: (context, provider, _) {
          if (provider.savedSearches.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border, size: 64, color: cs.onSurface.withOpacity(0.2)),
                  const SizedBox(height: 16),
                  Text(
                    "Нет сохранённых поисков",
                    style: TextStyle(color: cs.onSurface.withOpacity(0.5)),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.savedSearches.length,
            itemBuilder: (context, index) {
              final search = provider.savedSearches[index];
              return Dismissible(
                key: Key(search.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) {
                  provider.deleteSavedSearch(search.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Поиск удален")));
                },
                child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: cs.outlineVariant)
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(
                      search.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Text(
                          _formatFilters(search.filters),
                          style: TextStyle(color: cs.onSurface.withOpacity(0.7)),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          DateFormat.yMMMd().format(search.createdAt),
                          style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.4)),
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      provider.applySavedSearch(search);
                      Navigator.pop(context); // Close Saved Searches
                      Navigator.popAndPushNamed(context, '/home'); // Ensure to go to home? Or just pop until home
                      // Actually if opened from Profile, we need to go to Home.
                      // If opened from Filter -> Saved -> Apply, we want to go to Home.
                      // Let's assume we navigate to Home with index 0.
                       Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatFilters(Map<String, dynamic> filters) {
    final buffer = StringBuffer();
    if (filters['city'] != null) buffer.write("${filters['city']}, ");
    if (filters['type'] != null) buffer.write("${filters['type']}, ");
    return buffer.toString();
  }
}
