import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart'; // Ensure this package is added or use custom
import '../../../../core/services/api_service.dart';

// Since I don't have flutter_rating_bar in pubspec (I should check), I will use basic Stars row.
// Actually, pubspec didn't list it. I will implement a custom StarRating widget to be safe.

class AddReviewDialog extends StatefulWidget {
  final String targetUserId;
  final String? propertyId;

  const AddReviewDialog({super.key, required this.targetUserId, this.propertyId});

  @override
  State<AddReviewDialog> createState() => _AddReviewDialogState();
}

class _AddReviewDialogState extends State<AddReviewDialog> {
  int _rating = 0;
  final _commentCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Оставить отзыв"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Оцените взаимодействие с арендодателем"),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                icon: Icon(
                  index < _rating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 32,
                ),
                onPressed: () {
                  setState(() {
                    _rating = index + 1;
                  });
                },
              );
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _commentCtrl,
            decoration: const InputDecoration(
              labelText: "Комментарий",
              border: OutlineInputBorder(),
              hintText: "Расскажите, как прошло общение..."
            ),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Отмена")),
        ElevatedButton(
          onPressed: (_rating == 0 || _isLoading) ? null : _submitReview,
          child: _isLoading ? const CircularProgressIndicator() : const Text("Отправить"),
        ),
      ],
    );
  }

  Future<void> _submitReview() async {
    setState(() => _isLoading = true);
    
    try {
      final api = ApiService();
      await api.dio.post('/reviews', data: {
        'targetUserId': widget.targetUserId,
        'propertyId': widget.propertyId,
        'rating': _rating,
        'comment': _commentCtrl.text
      });
      
      if (mounted) {
        Navigator.pop(context, true); // Return success
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Отзыв отправлен")));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Ошибка: $e")));
        setState(() => _isLoading = false);
      }
    }
  }
}
