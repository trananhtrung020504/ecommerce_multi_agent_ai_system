import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/controller/chat_controller.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/controller/chat_state_notifier_controller.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/typedef/chat_response.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/widgets/chat_input_field.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/widgets/chat_message_bubble.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/widgets/pending_message_bubble.dart';

class ChatBotScreen extends ConsumerStatefulWidget {
  const ChatBotScreen({super.key});

  @override
  ConsumerState<ChatBotScreen> createState() => _ChatBotScreenState();
}

class _ChatBotScreenState extends ConsumerState<ChatBotScreen> with SingleTickerProviderStateMixin {
  late TextEditingController _controller;
  final ScrollController _scrollController = ScrollController();
  late AnimationController _animationController;
  String? _dismissedError;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _dismissError() {
    setState(() {
      _dismissedError = ref.read(chatProvider).value?.error;
    });
  }

  void _scrollToBottom() {
    SchedulerBinding.instance.addPostFrameCallback((_){
      if(_scrollController.hasClients){
        _scrollController.jumpTo(
          _scrollController.position.maxScrollExtent
        );
      }
    });
    }


  @override
  Widget build(BuildContext context) {
    final chatStateAsync = ref.watch(chatProvider);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    _scrollToBottom();
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0D1117) : const Color(0xFFF8F9FB),
      appBar: _buildAppBar(colors, isDark),
      body:   chatStateAsync.when(data: (chatState){
        final messages = chatState.messages;
        final hasPendingMessage = chatState.pendingMessage.isNotEmpty;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => {
            FocusScope.of(context).unfocus()
          },
          child: Column(
          children: [
            Expanded(
              child : messages.isEmpty && !hasPendingMessage && !(chatState.isLoading) 
                ? _buildEmptyState(colors, isDark,chatState) 
                : ListView.builder(  
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: messages.length + (hasPendingMessage ? 1 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6), 
                    itemBuilder: (context, idx){

                      if (hasPendingMessage && idx == messages.length) {
                        return PendingMessageBubble(
                          message: chatState.pendingMessage,
                          uploadProgress: chatState.uploadProgress,
                          uploadProgressComplete: chatState.uploadProgressComplete,
                        );
                      }

                      final message = messages[idx];
                      return ChatMessageBubble(chatMessage: message);
                    }
                  )
            ),

            if(chatState.isLoading)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.blue.shade600),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'AI đang suy nghĩ...',
                          style: TextStyle(
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),


            if (chatState.error != null && chatState.error != _dismissedError)
              _buildErrorSnackBar(chatState.error.toString()),


            ChatInputField(
              controller: _controller,
              isLoading: chatState.isLoading,

              isSocketConnected: chatState.isSocketConnected,
              isSocketConnecting: chatState.isSocketConnecting,


              onSend: () {
                final text = _controller.text.trim();
                if (text.isNotEmpty && !chatState.isLoading && !hasPendingMessage) {
                  ref.read(chatProvider.notifier).sendMessage(text,chatState.threadId);
                  _controller.clear();
                }
              },
            ),
          ],
                ),
        );
      }, error: (err,_) => Center(child: Text('Lỗi khi lấy tin nhắn'),) , loading: () => Center(child: CircularProgressIndicator(),))
    );
  }

  PreferredSizeWidget _buildAppBar(ColorScheme colors, bool isDark) {
    final chatState = ref.watch(chatProvider).value ?? ChatState();


    final isConnected = chatState.isSocketConnected;
    final isConnecting = chatState.isSocketConnecting;

    String statusText;
    Color statusColor;

    if (isConnecting) {
      statusText = 'Đang kết nối...';
      statusColor = Colors.orange.shade400;
    } else if (isConnected) {
      statusText = 'Trực tuyến';
      statusColor = Colors.green.shade400;
    } else {
      statusText = 'Ngoại tuyến';
      statusColor = Colors.red.shade400;
    }

    return AppBar(
      backgroundColor: isDark ? const Color(0xFF161B22) : Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      leading: Container(
        margin: const EdgeInsets.only(left: 8),
        child: Center(
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF30363D) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: colors.onSurface,
                size: 20,
              ),
            ),
          ),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.smart_toy_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Assistant',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ], 
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: PopupMenuButton(
            icon: Icon(Icons.more_vert_rounded, color: colors.onSurface),
            itemBuilder: (context) => [
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Icons.refresh_rounded, color: colors.onSurface, size: 18),
                    const SizedBox(width: 12),
                    const Text('Làm mới'),
                  ],
                ),
                onTap: () {
                },
              ),
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, color: Colors.red.shade400, size: 18),
                    const SizedBox(width: 12),
                    Text('Xóa chat', style: TextStyle(color: Colors.red.shade400)),
                  ],
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Xóa chat?'),
                      content: const Text('Tất cả tin nhắn sẽ bị xóa vĩnh viễn.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Hủy'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text('Xóa', style: TextStyle(color: Colors.red.shade400)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorSnackBar(String error) {
    return GestureDetector(
      onTap: _dismissError,
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.1),
          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade400, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                error,
                style: TextStyle(color: Colors.red.shade400, fontSize: 12),
              ),
            ),
            GestureDetector(
              onTap: _dismissError,
              child: Icon(Icons.close, color: Colors.red.shade400, size: 20),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildSkeletonLoader(bool isDark) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisAlignment: index % 2 == 0 ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (index % 2 != 0)
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF30363D) : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              if (index % 2 != 0) const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: index % 2 == 0
                        ? const Color(0xFFFF6BCB).withValues(alpha: 0.3)
                        : (isDark ? const Color(0xFF30363D) : Colors.grey.shade100),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: index % 2 == 0
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 120 + (index * 20).toDouble(),
                        height: 16,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF444C56) : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 150 + (index * 10).toDouble(),
                        height: 12,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF444C56) : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (index % 2 == 0) const SizedBox(width: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(ColorScheme colors, bool isDark,ChatState chatState) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),

              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFFF6BCB).withValues(alpha: 0.2),
                            const Color(0xFFA855F7).withValues(alpha: 0.2),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.smart_toy_rounded,
                        size: 56,
                        color: Color(0xFFFF6BCB),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Xin chào! Tôi là AI Assistant',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Hỏi tôi về sản phẩm, đơn hàng, hoặc bất kỳ thứ gì bạn cần. Tôi sẽ cố gắng giúp bạn!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildSuggestionChip('📦 Sản phẩm mới nhất',chatState),
                  _buildSuggestionChip('🔍 Tìm kiếm sản phẩm',chatState),
                  _buildSuggestionChip('❓ Câu hỏi thường gặp',chatState),
                  _buildSuggestionChip('💳 Hỗ trợ thanh toán',chatState),
                ],
              ),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String label, ChatState chatState) {
    return GestureDetector(
      onTap: () {
        _controller.text = label;
        ref.read(chatProvider.notifier).sendMessage(label,chatState.threadId);
        _controller.clear();
        _scrollToBottom();
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 20 * (1 - value)),
              child: child,
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFFF6BCB).withValues(alpha: 0.1),
                const Color(0xFFA855F7).withValues(alpha: 0.1),
              ],
            ),
            border: Border.all(
              color: const Color(0xFFFF6BCB).withValues(alpha: 0.5),
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFFFF6BCB),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
