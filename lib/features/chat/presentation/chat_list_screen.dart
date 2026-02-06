import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'chat_provider.dart';
import '../../auth/presentation/auth_provider.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
       context.read<ChatProvider>().initSocket();
       context.read<ChatProvider>().fetchChats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final authProvider = context.read<AuthProvider>();
    final currentUser = authProvider.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Сообщения')),
      body: chatProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : chatProvider.chats.isEmpty
              ? const Center(child: Text('У вас пока нет чатов'))
              : ListView.builder(
                  itemCount: chatProvider.chats.length,
                  itemBuilder: (context, index) {
                    final chat = chatProvider.chats[index];
                    
                    // Determine other user
                    final tenant = chat['tenantId'];
                    final landlord = chat['landlordId'];
                    final isTenant = currentUser?.id == (tenant is Map ? tenant['_id'] : tenant);
                    
                    final otherUser = isTenant ? landlord : tenant;
                    // Handle cases where populate might have failed or fields missing
                    final otherName = otherUser != null ? (otherUser['fullName'] ?? 'Unknown') : 'Unknown';
                    final otherAvatar = otherUser != null ? otherUser['avatar'] : null;
                    
                    final property = chat['propertyId'];
                    final propertyTitle = property != null ? property['title'] : 'Объекта нет';
                    final lastMessage = chat['lastMessage'];
                    
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: otherAvatar != null 
                            ? NetworkImage(otherAvatar) 
                            : null,
                        child: otherAvatar == null 
                            ? Text(otherName.isNotEmpty ? otherName[0].toUpperCase() : '?')
                            : null,
                      ),
                      title: Text(otherName),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            Text(propertyTitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                            if (lastMessage != null && lastMessage.toString().isNotEmpty)
                                Text(
                                    lastMessage is Map ? (lastMessage['text'] ?? '') : lastMessage.toString(), 
                                    maxLines: 1, 
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.normal),
                                ),
                        ],
                      ),
                      trailing: Text(
                              _formatTime(chat['updatedAt']),
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                      onTap: () {
                        Navigator.pushNamed(
                          context, 
                          '/chat_detail', 
                          arguments: chat
                        ).then((_) {
                           // Refresh list when coming back
                           context.read<ChatProvider>().fetchChats();
                        });
                      },
                    );
                  },
                ),
    );
  }

  String _formatTime(String? dateStr) {
      if (dateStr == null) return '';
      final date = DateTime.tryParse(dateStr);
      if (date == null) return '';
      return "${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }
}
