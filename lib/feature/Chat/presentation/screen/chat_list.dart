import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:book/core/config/navigation_controller.dart';
import 'package:book/core/constant/app_color.dart';
import '../widget/chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  static const String name = 'chat_list';

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  @override
  void initState() {
    super.initState();
    _updateUnreadCount();
    _listenForNewMessages();
  }

  Future<void> _updateUnreadCount() async {
    try {
      final currentUserId = Supabase.instance.client.auth.currentUser!.id;
      final unreadMessages = await Supabase.instance.client
          .from('chats')
          .select()
          .eq('receiver_id', currentUserId)
          .eq('is_read', false);

      final navController = Get.find<NavigationController>();
      navController.updateUnreadCount((unreadMessages as List).length);
    } catch (e) {
      print('Error updating unread count: $e');
    }
  }

  void _listenForNewMessages() {
    try {
      final currentUserId = Supabase.instance.client.auth.currentUser!.id;
      Supabase.instance.client
          .from('chats')
          .stream(primaryKey: ['id'])
          .eq('receiver_id', currentUserId)
          .listen((snapshot) {
            final navController = Get.find<NavigationController>();
            final unreadCount = (snapshot as List)
                .where((msg) => msg['is_read'] == false)
                .length;
            navController.updateUnreadCount(unreadCount);
          });
    } catch (e) {
      print('Error in message listener: $e');
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (messageDate == today) {
      return DateFormat('HH:mm').format(dateTime);
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else if (now.difference(dateTime).inDays < 7) {
      return DateFormat('EEE').format(dateTime);
    } else {
      return DateFormat('dd/MM/yy').format(dateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = Supabase.instance.client.auth.currentUser!.id;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Center(
          child: const Text(
            'Messages',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        centerTitle: false,
      ),
      backgroundColor: AppColors.backgroundColor,
      body: StreamBuilder<List<dynamic>>(
        stream: Supabase.instance.client
            .from('conversations')
            .stream(primaryKey: ['id'])
            .order('last_updated', ascending: false),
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
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Error loading messages: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData || (snapshot.data as List).isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.message_outlined,
                    size: 64,
                    color: AppColors.kAccentColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No messages yet',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start a conversation with a seller',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }

          // Sort conversations by lastUpdated in descending order
          final docs = (snapshot.data as List).cast<Map<String, dynamic>>();
          docs.sort((a, b) {
            final timestampA = a['last_updated'] as String?;
            final timestampB = b['last_updated'] as String?;
            if (timestampA == null) return 1;
            if (timestampB == null) return -1;
            final dateA = DateTime.parse(timestampA);
            final dateB = DateTime.parse(timestampB);
            return dateB.compareTo(dateA);
          });

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final conversationData = docs[index];

              final participants = List<String>.from(
                conversationData['participants'] ?? [],
              );
              final otherUserId = participants.firstWhere(
                (id) => id != currentUserId,
                orElse: () => '',
              );

              if (otherUserId.isEmpty) return const SizedBox();

              final lastMessage =
                  conversationData['last_message'] ?? 'No messages yet';
              final lastUpdated = conversationData['last_updated'] as String?;
              final bookName = conversationData['book_name'] ?? '';
              final conversationId = conversationData['id'] as String?;

              return FutureBuilder<Map<String, dynamic>?>(
                future: Supabase.instance.client
                    .from('user_profiles')
                    .select()
                    .eq('user_id', otherUserId)
                    .maybeSingle(),
                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData) {
                    return const SizedBox();
                  }

                  final userData = userSnapshot.data;
                  final otherUserName = userData?['name'] ?? 'Unknown User';
                  final otherUserImage = userData?['profile_image'] ?? '';

                  // Stream for unread messages in this conversation
                  return StreamBuilder<List<dynamic>>(
                    stream: Supabase.instance.client
                        .from('chats')
                        .stream(primaryKey: ['id'])
                        .eq('conversation_id', conversationId as String)
                        .order('created_at', ascending: false),
                    builder: (context, unreadSnapshot) {
                      final unreadMessages = unreadSnapshot.hasData
                          ? (unreadSnapshot.data as List)
                                .where(
                                  (msg) =>
                                      msg['receiver_id'] == currentUserId &&
                                      msg['is_read'] == false,
                                )
                                .toList()
                          : [];
                      final hasUnread = unreadMessages.isNotEmpty;
                      final unreadCount = unreadMessages.length;

                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: hasUnread
                              ? AppColors.primaryYellow.withValues(alpha: 0.1)
                              : AppColors.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: hasUnread
                                ? AppColors.primaryYellow
                                : AppColors.textSecondary.withValues(
                                    alpha: 0.2,
                                  ),
                            width: hasUnread ? 1.5 : 0.5,
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () async {
                              // Fetch full book data if we have bookId
                              final bookId =
                                  conversationData['bookId'] as String?;
                              Map<String, dynamic> fullPostData =
                                  conversationData;

                              if (bookId != null && bookId.isNotEmpty) {
                                try {
                                  final bookData = await Supabase
                                      .instance
                                      .client
                                      .from('books')
                                      .select()
                                      .eq('id', bookId)
                                      .maybeSingle();

                                  if (bookData != null) {
                                    // Merge conversation data with book data
                                    fullPostData = {
                                      ...conversationData,
                                      ...bookData,
                                      'bookId': bookId,
                                    };
                                  }
                                } catch (e) {
                                  print('Error fetching book data: $e');
                                  // Continue with conversation data if fetch fails
                                }
                              }

                              if (mounted) {
                                Get.to(
                                  () => ChatScreen(
                                    receiverId: otherUserId,
                                    receiverName: otherUserName,
                                    receiverImage: otherUserImage,
                                    postData: fullPostData,
                                  ),
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // User Avatar with badge
                                  Stack(
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.grey[700],
                                        ),
                                        child: otherUserImage.isNotEmpty
                                            ? ClipOval(
                                                child: Image.network(
                                                  otherUserImage,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) {
                                                        return const Icon(
                                                          Icons.person,
                                                          color: Colors.grey,
                                                        );
                                                      },
                                                ),
                                              )
                                            : const Icon(
                                                Icons.person,
                                                color: Colors.grey,
                                              ),
                                      ),
                                      // Unread badge
                                      if (hasUnread)
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            width: 24,
                                            height: 24,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Color(0xFFd46211),
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              unreadCount > 9
                                                  ? '9+'
                                                  : '$unreadCount',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(width: 12),
                                  // Chat Info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                otherUserName,
                                                style: const TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            if (lastUpdated != null)
                                              Text(
                                                _formatTime(
                                                  DateTime.parse(lastUpdated),
                                                ),
                                                style: const TextStyle(
                                                  color:
                                                      AppColors.textSecondary,
                                                  fontSize: 12,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        if (bookName.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 6,
                                            ),
                                            child: Text(
                                              '📚 $bookName',
                                              style: const TextStyle(
                                                color: AppColors.primaryYellow,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        Text(
                                          lastMessage.isEmpty
                                              ? 'No messages yet'
                                              : lastMessage,
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
