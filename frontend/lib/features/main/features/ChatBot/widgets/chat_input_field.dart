import 'package:flutter/material.dart';

class ChatInputField extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isLoading;
  final bool isInterrupted;
  final String? interruptedMessage;
  final bool isSocketConnected;
  final bool isSocketConnecting;

  const ChatInputField({
    super.key,
    required this.controller,
    required this.onSend,
    this.isLoading = false,
    this.isInterrupted = false,
    this.interruptedMessage,
    this.isSocketConnected = false,
    this.isSocketConnecting = false,
  });

  @override
  State<ChatInputField> createState() => _ChatInputFieldState();
}

class _ChatInputFieldState extends State<ChatInputField> with SingleTickerProviderStateMixin {
  late FocusNode _focusNode;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0D1117) : const Color(0xFFF8F9FB),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF30363D) : const Color(0xFFE8ECF0),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              if (widget.isInterrupted && widget.interruptedMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.8, end: 1).animate(
                      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.orange.withValues(alpha: 0.15),
                            Colors.orange.withValues(alpha: 0.08),
                          ],
                        ),
                        border: Border.all(
                          color: Colors.orange.withValues(alpha: 0.4),
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: Colors.orange.shade600,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              widget.interruptedMessage!,
                              style: TextStyle(
                                color: Colors.orange.shade700,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),


              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [

                  Expanded(
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF161B22)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: _focusNode.hasFocus
                                  ? const Color(0xFFFF6BCB)
                                  : (isDark
                                      ? const Color(0xFF30363D)
                                      : const Color(0xFFE8ECF0)),
                              width: _focusNode.hasFocus ? 2 : 1,
                            ),
                            boxShadow: _focusNode.hasFocus
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFFFF6BCB)
                                          .withValues(alpha: 0.15),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [],
                          ),
                          child: TextField(
                            controller: widget.controller,
                            focusNode: _focusNode,

                            enabled: true,
                            maxLines: null,
                            minLines: 1,
                            maxLength: 500,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: widget.isSocketConnecting 
                                  ? 'Đang kết nối...'
                                  : (!widget.isSocketConnected 
                                      ? 'Chờ kết nối lại...'
                                      : (widget.isLoading ? 'AI đang suy nghĩ...' : 'Hỏi bot gì đó...')),
                              hintStyle: TextStyle(
                                color: colors.onSurfaceVariant
                                    .withValues(alpha: 0.6),
                                fontWeight: FontWeight.w400,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              counterText: '',
                              prefixIcon: Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: Icon(
                                  Icons.message_rounded,
                                  color: _focusNode.hasFocus
                                      ? const Color(0xFFFF6BCB)
                                      : colors.onSurfaceVariant
                                          .withValues(alpha: 0.5),
                                  size: 20,
                                ),
                              ),
                            ),
                            style: TextStyle(
                              color: colors.onSurface,
                              fontSize: 14,
                              height: 1.5,
                            ),
                            cursorColor: const Color(0xFFFF6BCB),
                            onChanged: (value) {
                              setState(() {});
                            },
                          ),
                        ),

                        if (widget.isLoading || widget.isSocketConnecting || !widget.isSocketConnected)
                          AbsorbPointer(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),

                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),


                  Tooltip(
                    message: widget.isSocketConnecting 
                        ? 'Đang kết nối...'
                        : (!widget.isSocketConnected
                            ? 'Đang cố gắng kết nối lại'
                            : 'Gửi'),
                    child: GestureDetector(
                      onTap: (widget.isLoading || 
                              widget.isSocketConnecting || 
                              !widget.isSocketConnected)
                          ? null
                          : () {
                              if (widget.controller.text.trim().isNotEmpty) {
                                widget.onSend();

                                FocusScope.of(context).unfocus();
                              }
                            },
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.9, end: 1).animate(
                          CurvedAnimation(
                            parent: _animationController,
                            curve: Curves.easeOut,
                          ),
                        ),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: (widget.isLoading || 
                                      widget.isSocketConnecting ||
                                      !widget.isSocketConnected)
                                ? LinearGradient(
                                    colors: [
                                      colors.outlineVariant
                                          .withValues(alpha: 0.5),
                                      colors.outlineVariant
                                          .withValues(alpha: 0.3),
                                    ],
                                  )
                                : const LinearGradient(
                                    colors: [
                                      Color(0xFFFF6BCB),
                                      Color(0xFFA855F7),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                            shape: BoxShape.circle,
                            boxShadow: (widget.isLoading || 
                                       widget.isSocketConnecting ||
                                       !widget.isSocketConnected)
                                ? []
                                : [
                                    BoxShadow(
                                      color: const Color(0xFFFF6BCB)
                                          .withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                          ),
                          child: Center(
                            child: (widget.isLoading || widget.isSocketConnecting)
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        colors.onSurface,
                                      ),
                                    ),
                                  )
                                : Icon(
                                    Icons.send_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                        ),
                      ),
                    ),
                  ),
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
