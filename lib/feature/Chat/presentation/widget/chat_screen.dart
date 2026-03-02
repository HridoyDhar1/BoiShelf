import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:book/core/constant/app_color.dart';

class ChatScreen extends StatefulWidget {
  final String receiverId;
  final String receiverName;
  final String receiverImage;
  final Map<String, dynamic> postData;
  const ChatScreen({
    super.key,
    required this.receiverId,
    required this.receiverName,
    required this.receiverImage,
    required this.postData,
  });
  factory ChatScreen.fromArgs(Map<String, dynamic>? args) {
    args ??= {};
    return ChatScreen(
      receiverId: args['receiverId'] ?? '',
      receiverName: args['receiverName'] ?? 'Unknown',
      receiverImage: args['receiverImage'] ?? '',
      postData: args['postData'] ?? {},
    );
  }

  static const String name = 'chat_screen';
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final currentUserId = Supabase.instance.client.auth.currentUser!.id;
  bool _showPostPreview = true;

  @override
  void initState() {
    super.initState();
    _markMessagesAsRead();
  }

  Future<void> _markMessagesAsRead() async {
    try {
      // Create normalized conversationId - always put smaller ID first
      final ids = [currentUserId, widget.receiverId];
      ids.sort();
      final conversationId = '${ids[0]}_${ids[1]}';

      // Mark unread messages as read
      await Supabase.instance.client
          .from('chats')
          .update({'is_read': true})
          .eq('conversation_id', conversationId)
          .eq('receiver_id', currentUserId)
          .eq('is_read', false);
    } catch (e) {
      print('Error marking messages as read: $e');
    }
  }

  Stream<List<dynamic>> _getMessagesStream() {
    // Create normalized conversationId - always put smaller ID first
    final ids = [currentUserId, widget.receiverId];
    ids.sort();
    final normalizedId = '${ids[0]}_${ids[1]}';

    print('DEBUG: Querying messages with normalizedId: $normalizedId');

    final controller = StreamController<List<dynamic>>();

    // Query messages from Supabase
    try {
      Supabase.instance.client
          .from('chats')
          .stream(primaryKey: ['id'])
          .eq('conversation_id', normalizedId)
          .order('created_at', ascending: false)
          .listen(
            (List<Map<String, dynamic>> data) {
              // Already List<Map<String, dynamic>>, no need to cast
              final messages = data;

              // Sort by timestamp
              messages.sort((a, b) {
                final aTime = a['created_at'] != null
                    ? DateTime.parse(a['created_at'] as String)
                    : DateTime(1970);
                final bTime = b['created_at'] != null
                    ? DateTime.parse(b['created_at'] as String)
                    : DateTime(1970);
                return bTime.compareTo(aTime);
              });

              print('DEBUG: Total unique messages: ${messages.length}');

              if (!controller.isClosed) {
                controller.add(messages);
              }
            },
            onError: (e) {
              if (!controller.isClosed) {
                controller.add([]);
              }
            },
          );
    } catch (e) {
      print('Error setting up message stream: $e');
      if (!controller.isClosed) {
        controller.addError(e);
      }
    }

    return controller.stream;
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final messageText = _messageController.text.trim();
    // Create normalized conversationId - always put smaller ID first
    final ids = [currentUserId, widget.receiverId];
    ids.sort();
    final conversationId = '${ids[0]}_${ids[1]}';

    print('DEBUG: Sending message with conversationId: $conversationId');
    print('DEBUG: Current User ID: $currentUserId');
    print('DEBUG: Receiver ID: ${widget.receiverId}');

    try {
      // Check if conversation exists
      final existingConv = await Supabase.instance.client
          .from('conversations')
          .select()
          .eq('id', conversationId)
          .maybeSingle();

      if (existingConv == null) {
        // Create conversation if it doesn't exist
        await Supabase.instance.client.from('conversations').insert({
          'id': conversationId,
          'participants': [currentUserId, widget.receiverId],
          'last_message': messageText,
          'last_updated': DateTime.now().toIso8601String(),
          'book_name': widget.postData['book_name'] ?? '',
          'book_id': widget.postData['book_id'] ?? '',
        });
        print('DEBUG: Created new conversation');
      } else {
        // Update existing conversation
        await Supabase.instance.client
            .from('conversations')
            .update({
              'last_message': messageText,
              'last_updated': DateTime.now().toIso8601String(),
            })
            .eq('id', conversationId);
        print('DEBUG: Updated existing conversation');
      }

      // Add message to chats collection
      await Supabase.instance.client.from('chats').insert({
        'sender_id': currentUserId,
        'receiver_id': widget.receiverId,
        'message': messageText,
        'created_at': DateTime.now().toIso8601String(),
        'conversation_id': conversationId,
        'is_read': false,
      });

      print('DEBUG: Message added to chats collection');
      _messageController.clear();
    } catch (e) {
      print('Error sending message: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error sending message: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryYellow,
        title: Row(
          children: [const SizedBox(width: 10), Text(widget.receiverName)],
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppColors.backgroundColor,
        child: Column(
          children: [
            // Post Preview - collapsible
            if (_showPostPreview)
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.textSecondary.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    _buildPostPreview(),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12, bottom: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _showPostPreview = false),
                          child: Icon(
                            Icons.close,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            // Messages List
            Expanded(
              child: StreamBuilder<List<dynamic>>(
                stream: _getMessagesStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primaryYellow,
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error loading messages',
                            style: TextStyle(
                              color: Colors.red[400],
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              snapshot.error.toString(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 64,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No messages yet',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Start the conversation',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final messages = snapshot.data!;

                  return ListView.builder(
                    reverse: true,
                    itemCount: messages.length,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 8,
                    ),
                    itemBuilder: (context, index) {
                      final data = messages[index];
                      final isMe = data['senderId'] == currentUserId;
                      final message = data['message'] ?? '';
                      final senderId = data['senderId'] ?? 'unknown';

                      print(
                        'DEBUG: Message $index - SenderId: $senderId, IsMe: $isMe, Message: $message',
                      );

                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          margin: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isMe
                                ? AppColors.primaryYellow
                                : AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            message,
                            style: TextStyle(
                              color: isMe
                                  ? Colors.black
                                  : AppColors.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            // Message Input
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                border: Border(
                  top: BorderSide(
                    color: AppColors.textSecondary.withValues(alpha: 0.2),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: const TextStyle(
                          color: AppColors.textSecondary,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        filled: true,
                        fillColor: AppColors.backgroundColor,
                      ),
                      style: const TextStyle(color: AppColors.textPrimary),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryYellow,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.black),
                      onPressed: sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostPreview() {
    final post = widget.postData;

    // Extract data with fallbacks
    final bookName = post['book_name'] ?? post['bookName'] ?? 'Book';
    final price = post['price'] ?? 0.0;
    // Use condition field, fallback to category, then Unknown
    final condition =
        (post['condition'] != null && post['condition'].toString().isNotEmpty)
        ? post['condition']
        : (post['category'] ?? 'Not Specified');
    final images = post['images'] as List? ?? [];

    // Simple card - no complex async logic
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryYellow, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Book Image
          if (images.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                images[0],
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.image_not_supported,
                      color: AppColors.textSecondary,
                      size: 40,
                    ),
                  );
                },
              ),
            )
          else
            Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.image_not_supported,
                color: AppColors.textSecondary,
                size: 40,
              ),
            ),
          const SizedBox(height: 12),
          // Book Title
          Text(
            bookName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          // Price
          Text(
            '৳ ${price is num ? price.toStringAsFixed(0) : price.toString()}',
            style: const TextStyle(
              color: AppColors.primaryYellow,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          // Condition
          if (condition.isNotEmpty && condition != 'Not Specified')
            Text(
              'Condition: $condition',
              style: const TextStyle(
                color: AppColors.primaryYellow,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            )
          else
            Text(
              'Condition: $condition',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }
}
