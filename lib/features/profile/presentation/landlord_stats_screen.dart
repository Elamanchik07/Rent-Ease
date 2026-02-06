import 'package:flutter/material.dart';
import '../../../../core/services/api_service.dart';
import 'package:intl/intl.dart';

class LandlordStatsScreen extends StatefulWidget {
  const LandlordStatsScreen({super.key});

  @override
  State<LandlordStatsScreen> createState() => _LandlordStatsScreenState();
}

class _LandlordStatsScreenState extends State<LandlordStatsScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _stats;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    try {
      final api = ApiService();
      final response = await api.dio.get('/stats/landlord');
      if (mounted) {
        setState(() {
          _stats = response.data['data'];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Статистика")),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator()) 
          : _error != null 
              ? Center(child: Text("Ошибка: $_error"))
              : _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_stats == null) return const SizedBox();
    
    final totalViews = _stats!['totalViews'] ?? 0;
    final totalFavorites = _stats!['totalFavorites'] ?? 0;
    final totalChats = _stats!['totalChats'] ?? 0;
    final history = (_stats!['viewsHistory'] as List).cast<Map<String, dynamic>>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildStatCards(totalViews, totalFavorites, totalChats),
        const SizedBox(height: 32),
        const Text("Динамика просмотров (30 дней)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
           height: 250,
           padding: const EdgeInsets.all(16),
           decoration: BoxDecoration(
             color: Theme.of(context).cardColor,
             borderRadius: BorderRadius.circular(16),
             boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]
           ),
           child: _buildBarChart(history, context),
        ),
      ],
    );
  }

  Widget _buildStatCards(int views, int favorites, int chats) {
      return Row(
          children: [
              Expanded(child: _buildCard("Просмотры", views.toString(), Icons.visibility, Colors.blue)),
              const SizedBox(width: 8),
              Expanded(child: _buildCard("Избранное", favorites.toString(), Icons.favorite, Colors.red)),
              const SizedBox(width: 8),
              Expanded(child: _buildCard("Чаты", chats.toString(), Icons.chat, Colors.green)),
          ],
      );
  }

  Widget _buildCard(String title, String value, IconData icon, Color color) {
      return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.3))
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(height: 8),
                  Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
                  Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              ],
          ),
      );
  }

  Widget _buildBarChart(List<Map<String, dynamic>> history, BuildContext context) {
      if (history.isEmpty) return const Center(child: Text("Нет данных"));

      // Find max count for scaling
      int maxCount = 0;
      for (var h in history) {
          int count = h['count'] ?? 0;
          if (count > maxCount) maxCount = count;
      }
      if (maxCount == 0) maxCount = 1;

      return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: history.map((item) {
              final count = item['count'] as int;
              final dateStr = item['_id'] as String; // YYYY-MM-DD
              final date = DateTime.parse(dateStr);
              final day = "${date.day}/${date.month}";
              final heightFactor = count / maxCount;

              return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                      Text(count.toString(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Container(
                          width: 12,
                          height: 150 * heightFactor,
                          decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              borderRadius: BorderRadius.circular(4)
                          ),
                      ),
                      const SizedBox(height: 4),
                      Text(day, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
              );
          }).toList(),
      );
  }
}
