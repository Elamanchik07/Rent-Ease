import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../../../../core/services/api_service.dart';
import '../../../../core/constants/api_constants.dart';

class ChatProvider extends ChangeNotifier {
  final ApiService _apiService;
  List<dynamic> _chats = [];
  Map<String, dynamic> _messagesMap = {};
  bool _isLoading = false;
  bool _isConnected = false;
  String? _errorMessage;
  IO.Socket? _socket;
  String? _currentChatId;

  // Typing status
  List<String> _typingUsers = [];
  List<String> get typingUsers => _typingUsers;

  ChatProvider(this._apiService);
  
  List<dynamic> get chats => _chats;
  List<dynamic> get messages {
    final messagesList = _messagesMap.values.toList();
    messagesList.sort((a, b) {
      final aTime = a['createdAt'] ?? DateTime.now().toIso8601String();
      final bTime = b['createdAt'] ?? DateTime.now().toIso8601String();
      return aTime.compareTo(bTime);
    });
    return messagesList;
  }
  bool get isLoading => _isLoading;
  bool get isConnected => _isConnected;
  String? get errorMessage => _errorMessage;

  void initSocket() async {
    final token = await _apiService.getToken();
    if (token == null) return;

    final baseUrl = ApiConstants.baseUrl.replaceAll('/api', '');
    
    _socket?.disconnect();
    _socket = IO.io(baseUrl, IO.OptionBuilder()
      .setTransports(['websocket'])
      .setAuth({'token': token})
      .enableAutoConnect()
      .build());

    _socket!.onConnect((_) {
      print('✅ Connected to Socket.io');
      _isConnected = true;
      notifyListeners();
    });

    _socket!.onDisconnect((_) {
      print('❌ Disconnected from Socket.io');
      _isConnected = false;
      notifyListeners();
    });

    _socket!.on('receive_message', (data) {
      // If we are in the chat list (not in specific chat), we might want to update last message
      // But for now, let's just update messages if we are in that chat
      if (_currentChatId == data['chatId']) {
        final messageId = data['_id'] ?? data['id'];
        _messagesMap[messageId] = data;
        
        // Mark as seen immediately if we are viewing this chat
        markAsRead(_currentChatId!);
        
        notifyListeners();
      }
      // Also update chat list preview if needed (simplified)
      // We would ideally update _chats list item matching chatId
    });

    _socket!.on('typing', (data) {
       if (_currentChatId == data['chatId']) {
         if (!_typingUsers.contains(data['userId'])) {
            _typingUsers.add(data['userId']);
            notifyListeners();
         }
       }
    });

    _socket!.on('stop_typing', (data) {
       if (_currentChatId == data['chatId']) {
         _typingUsers.remove(data['userId']);
         notifyListeners();
       }
    });

    _socket!.on('messages_seen', (data) {
        // data = { chatId, userId } (who saw messages)
        if (_currentChatId == data['chatId']) {
            // Update all my messages status to 'seen'
             // This logic depends on what fields we have, but essentially re-fetch or manual update
             // manual update for performance:
             _messagesMap.updateAll((key, val) {
                 if (val['senderId'] != data['userId']) { // if I sent it, and they saw it
                     val['status'] = 'seen';
                     val['isRead'] = true;
                 }
                 return val;
             });
             notifyListeners();
        }
    });

    _socket!.connect();
  }

  void joinChat(String chatId) {
    if (_currentChatId != chatId) {
        _currentChatId = chatId;
        _messagesMap.clear();
        _socket?.emit('join_chat', chatId);
        fetchMessages(chatId);
        markAsRead(chatId);
    }
  }

  void leaveChat() {
      if (_currentChatId != null) {
          _socket?.emit('leave_chat', _currentChatId);
          _currentChatId = null;
          _typingUsers.clear();
      }
  }

  void startTyping(String chatId) {
      _socket?.emit('typing', chatId);
  }

  void stopTyping(String chatId) {
      _socket?.emit('stop_typing', chatId);
  }

  Future<void> markAsRead(String chatId) async {
      try {
          await _apiService.dio.put('${ApiConstants.chats}/$chatId/read');
          // Update local state is handled by socket event 'messages_seen' usually, 
          // but we can also set incoming messages to seen locally? 
          // Actually markAsRead is "I saw THEIR messages".
      } catch (e) {
          print("Error marking as read: $e");
      }
  }

  Future<void> fetchChats() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.dio.get(ApiConstants.chats);
      _chats = response.data;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMessages(String chatId) async {
    try {
      final response = await _apiService.dio.get('${ApiConstants.chats}/$chatId/messages');
      final messagesList = response.data as List;
      _messagesMap.clear();
      for (var message in messagesList) {
        final messageId = message['_id'] ?? message['id'];
        _messagesMap[messageId] = message;
      }
      notifyListeners();
    } catch (e) {
      print('Error fetching messages: $e');
    }
  }

  Future<bool> sendMessage(String chatId, String text) async {
    if (text.trim().isEmpty) return false;

    try {
      final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
      final tempMessage = {
        '_id': tempId,
        'chatId': chatId,
        'text': text.trim(),
        'createdAt': DateTime.now().toIso8601String(),
        'senderId': {'_id': 'me'}, // Temporary
        'status': 'sent',
        'pending': true,
      };
      _messagesMap[tempId] = tempMessage;
      notifyListeners();

      final response = await _apiService.dio.post(
        '${ApiConstants.chats}/$chatId/messages',
        data: {'text': text.trim()},
      );

      _messagesMap.remove(tempId);
      final realMessage = response.data;
      _messagesMap[realMessage['_id']] = realMessage;
      notifyListeners();
      return true;
    } catch (e) {
      _messagesMap.removeWhere((key, val) => val['pending'] == true);
      notifyListeners();
      return false;
    }
  }

  Future<dynamic> createOrGetChat(String propertyId) async {
    try {
      final response = await _apiService.dio.post(ApiConstants.chats, data: {
        'propertyId': propertyId,
      });
      return response.data;
    } on DioException catch (e) {
      final errorMsg = e.response?.data['message'] ?? 'Ошибка создания чата';
      _errorMessage = errorMsg;
      throw Exception(errorMsg);
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    }
  }
}
