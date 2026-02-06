import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'chat_provider.dart';
import '../../auth/presentation/auth_provider.dart';
import 'dart:async';

class ChatDetailScreen extends StatefulWidget {
  final Map<String, dynamic> chat;
  const ChatDetailScreen({super.key, required this.chat});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    final provider = context.read<ChatProvider>();
    provider.joinChat(widget.chat['_id']);
  }

  @override
  void dispose() {
    context.read<ChatProvider>().leaveChat();
    _msgController.dispose();
    _scrollController.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  void _onTextChanged(String text) {
      final provider = context.read<ChatProvider>();
      if (text.isNotEmpty) {
          provider.startTyping(widget.chat['_id']);
          
          _typingTimer?.cancel();
          _typingTimer = Timer(const Duration(milliseconds: 1000), () {
               provider.stopTyping(widget.chat['_id']);
          });
      } else {
          provider.stopTyping(widget.chat['_id']);
      }
  }

  void _sendMessage() {
      if (_msgController.text.trim().isEmpty) return;
      
      context.read<ChatProvider>().sendMessage(widget.chat['_id'], _msgController.text);
      _msgController.clear();
      context.read<ChatProvider>().stopTyping(widget.chat['_id']);
      _scrollToBottom();
  }

  void _scrollToBottom() {
      if (_scrollController.hasClients) {
          _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
          );
      }
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final authProvider = context.read<AuthProvider>();
    final currentUser = authProvider.user;
    final messages = chatProvider.messages;
    final otherIsTyping = chatProvider.typingUsers.isNotEmpty; // Simplified, assumes 1-1 chat

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chat['propertyId']?['title'] ?? 'Чат'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isMe = (msg['senderId'] is Map ? msg['senderId']['_id'] : msg['senderId']) == currentUser?.id;
                
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe ? Theme.of(context).primaryColor : Colors.grey[200],
                      borderRadius: BorderRadius.circular(16).copyWith(
                        bottomRight: isMe ? Radius.zero : const Radius.circular(16),
                        bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
                      ),
                    ),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          msg['text'],
                          style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatTime(msg['createdAt']),
                              style: TextStyle(
                                fontSize: 10,
                                color: isMe ? Colors.white70 : Colors.black54,
                              ),
                            ),
                            if (isMe) ...[
                                const SizedBox(width: 4),
                                Icon(
                                    _getStatusIcon(msg['status']),
                                    size: 12,
                                    color: Colors.white70,
                                )
                            ]
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (otherIsTyping)
             const Padding(
                 padding: EdgeInsets.only(left: 16, bottom: 8),
                 child: Align(
                     alignment: Alignment.centerLeft,
                     child: Text("Печатает...", style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                 ),
             ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Theme.of(context).cardColor, boxShadow: [BoxShadow(blurRadius: 4, color: Colors.black12)]),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    onChanged: _onTextChanged,
                    decoration: const InputDecoration(
                      hintText: 'Напишите сообщение...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  color: Theme.of(context).primaryColor,
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(String? dateStr) {
      if (dateStr == null) return '';
      final date = DateTime.tryParse(dateStr)?.toLocal();
      if (date == null) return '';
      return "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
  }

  IconData _getStatusIcon(String? status) {
      switch (status) {
          case 'sent': return Icons.check;
          case 'delivered': return Icons.done_all;
          case 'seen': return Icons.done_all; // colored blue ideally, but icon same
          default: return Icons.access_time;
      }
  }
}
