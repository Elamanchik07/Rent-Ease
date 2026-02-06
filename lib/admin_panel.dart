import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/properties/presentation/properties_provider.dart';
import 'core/services/api_service.dart';
import 'core/constants/api_constants.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _users = [];
  bool _isLoadingUsers = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabSelection);
    
    // Initial fetch
    _fetchModeration();
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging) return;
    
    if (_tabController.index == 0) {
      _fetchModeration();
    } else if (_tabController.index == 1) {
      context.read<PropertiesProvider>().fetchProperties();
    } else if (_tabController.index == 2) {
      _fetchUsers();
    }
  }

  void _fetchModeration() {
    context.read<PropertiesProvider>().fetchProperties(status: 'pending');
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoadingUsers = true);
    try {
      final api = ApiService(); // Should ideally use DI or context provider if authenticated
      // Ideally reuse the authenticated dio instance:
      final authProvider = context.read<AuthProvider>();
      // We assume ApiService handles token internally or we need to ensure it's set.
      // Since ApiService is singleton-like in usage here or uses stored token:
      final response = await api.dio.get('/auth/users');
      setState(() {
        _users = response.data;
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoadingUsers = false);
    }
  }

  Future<void> _deleteUser(String userId) async {
      try {
           final api = ApiService();
           await api.dio.delete('/auth/users/$userId');
           if (mounted) {
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Пользователь удален')));
               _fetchUsers();
           }
      } catch(e) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Панель управления'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: cs.primary,
          unselectedLabelColor: cs.onSurface.withOpacity(0.5),
          indicatorColor: cs.primary,
          tabs: const [
            Tab(icon: Icon(Icons.gavel), text: 'Модерация'),
            Tab(icon: Icon(Icons.list), text: 'Все'),
            Tab(icon: Icon(Icons.people), text: 'Пользователи'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildModerationList(cs),
          _buildAllPropertiesList(cs),
          _buildUsersList(cs),
        ],
      ),
    );
  }

  Widget _buildModerationList(ColorScheme cs) {
    return Consumer<PropertiesProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        
        final pending = provider.properties.where((p) => p.status == 'pending').toList();
        
        if (pending.isEmpty) {
            return const Center(child: Text("Нет объявлений на модерации"));
        }

        return ListView.builder(
          itemCount: pending.length,
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final property = pending[index];
            
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (property.images.isNotEmpty)
                    ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: Image.network(
                            property.images.first, 
                            height: 150, 
                            width: double.infinity, 
                            fit: BoxFit.cover
                        ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            Text(property.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text("${property.price} ${property.currency ?? '₸'} • ${property.city}"),
                            const SizedBox(height: 16),
                            Row(
                                children: [
                                    Expanded(
                                        child: ElevatedButton.icon(
                                            icon: const Icon(Icons.check),
                                            label: const Text("Одобрить"),
                                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                            onPressed: () => _moderateProperty(property.id, 'active'),
                                        ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                        child: ElevatedButton.icon(
                                            icon: const Icon(Icons.close),
                                            label: const Text("Отклонить"),
                                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                            onPressed: () => _moderateProperty(property.id, 'rejected'),
                                        ),
                                    ),
                                ],
                            )
                        ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _moderateProperty(String id, String status) async {
      try {
          final api = ApiService(); 
          await api.dio.put('${ApiConstants.properties}/$id', data: {'status': status});
          
          if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Статус обновлен: $status')));
              _fetchModeration();
          }
      } catch (e) {
          if (mounted) {
               ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
          }
      }
  }

  Widget _buildAllPropertiesList(ColorScheme cs) {
      return Consumer<PropertiesProvider>(
        builder: (context, provider, _) {
           if (provider.isLoading) return const Center(child: CircularProgressIndicator());
           
           return ListView.builder(
               itemCount: provider.properties.length,
               itemBuilder: (context, index) {
                   final p = provider.properties[index];

                   return ListTile(
                       title: Text(p.title),
                       subtitle: Text(p.status),
                       trailing: Row(
                         mainAxisSize: MainAxisSize.min,
                         children: [
                           Chip(
                               label: Text(p.status), 
                               backgroundColor: p.status == 'active' ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1)
                           ),
                           IconButton(
                             icon: const Icon(Icons.delete, color: Colors.red),
                             onPressed: () => _deleteProperty(p.id),
                           )
                         ],
                       ),
                   );
               }
           );
        }
      );
  }

  Future<void> _deleteProperty(String id) async {
     try {
          final api = ApiService(); 
          await api.dio.delete('${ApiConstants.properties}/$id');
          if (mounted) {
              context.read<PropertiesProvider>().fetchProperties();
          }
      } catch (e) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      }
  }

  Widget _buildUsersList(ColorScheme cs) {
    if (_isLoadingUsers) return const Center(child: CircularProgressIndicator());
    if (_users.isEmpty) return const Center(child: Text("Нет пользователей"));

    return ListView.builder(
      itemCount: _users.length,
      itemBuilder: (context, index) {
        final user = _users[index];
        final id = user['_id'] ?? user['id'];
        final role = user['role'] ?? 'user';
        final name = user['fullName'] ?? 'Без имени';
        final email = user['email'] ?? '';

        return ListTile(
          leading: CircleAvatar(child: Text(name[0].toUpperCase())),
          title: Text(name),
          subtitle: Text("$email ($role)"),
          trailing: role != 'admin' ? IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _deleteUser(id),
          ) : null,
        );
      },
    );
  }
}
