import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/models/chat_message.dart';

class ChatMessageBubble extends StatefulWidget {
  final ChatMessage chatMessage;

  const ChatMessageBubble({
    super.key,
    required this.chatMessage,
  });

  @override
  State<ChatMessageBubble> createState() => _ChatMessageBubbleState();
}

class _ChatMessageBubbleState extends State<ChatMessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final maxBubbleWidth = screenWidth * 0.8;


    if (widget.chatMessage is TextMessage) {
      final textMsg = widget.chatMessage as TextMessage;
      print(' TextMessage - Type: ${textMsg.type}, IsBot: ${textMsg.isBot}, Text: "${textMsg.text}"');
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Align(
        alignment: widget.chatMessage.isBot ? Alignment.centerLeft : Alignment.centerRight,
        child: widget.chatMessage is TextMessage 
          ? _buildTextBubble(context, isDark, maxBubbleWidth)
          : widget.chatMessage is ProductListMessage
            ? _buildProductListBubble(context, isDark, maxBubbleWidth)
          : widget.chatMessage is ProductDetailMessage
            ? _buildProductDetailBubble(context, isDark, maxBubbleWidth)
          : widget.chatMessage is OrderDetailMessage
            ? _buildOrderDetailBubble(context, isDark, maxBubbleWidth)
          : widget.chatMessage is DepositQrMessage
            ? _buildDepositQrBubble(context, isDark, maxBubbleWidth)
          : widget.chatMessage is ErrorMessage
            ? _buildErrorBubble(context, isDark, maxBubbleWidth)
            : _buildTextBubble(context, isDark, maxBubbleWidth)
      ),
    );
  }

  Widget _buildDepositQrBubble(BuildContext context, bool isDark, double maxWidth) {
    final depositMsg = widget.chatMessage as DepositQrMessage;

    final Color boxColor = isDark ? Colors.purpleAccent.shade400 : Colors.purple.shade100;
    final Color textColor = isDark ? Colors.white : Colors.purple.shade900;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(Icons.support_agent, size: 28, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: BotChatBubbleWithTail(
                  backgroundColor: boxColor,
                  borderColor: Colors.transparent,
                  borderRadius: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        depositMsg.message,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (depositMsg.amount > 0)
                        Text(
                          'So tien: ${NumberFormat('#,###', 'vi_VN').format(depositMsg.amount)} VND',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (depositMsg.orderUrl.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: QrImageView(
                            data: depositMsg.orderUrl,
                            version: QrVersions.auto,
                            size: 180,
                          ),
                        ),
                      ]
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _buildTextBubble(BuildContext context, bool isDark, double maxWidth) {
    final textMsg = widget.chatMessage as TextMessage;
    final isUserMessage = !textMsg.isBot;


    late Color backgroundColor;
    late Color textColor;

    if (isUserMessage) {

      backgroundColor = Colors.blue.shade600;
      textColor = Colors.white;

      return Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          textMsg.text,
          textAlign: TextAlign.left,
          style: TextStyle(
            color: textColor,
            fontSize: 14,
            height: 1.4,
          ),
        ),
      );
    } else {

      if (isDark) {
        backgroundColor = Colors.purpleAccent.shade400;
        textColor = Colors.white;
      } else {
        backgroundColor = Colors.purple.shade100;
        textColor = Colors.purple.shade900;
      }

      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Icon(Icons.support_agent, size: 28, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: BotChatBubbleWithTail(
                backgroundColor: backgroundColor,
                borderColor: Colors.transparent,
                borderRadius: 14,
                child: Text(
                  textMsg.text,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }


  Widget _buildErrorBubble(BuildContext context, bool isDark, double maxWidth) {
    final errorMsg = widget.chatMessage as ErrorMessage;

    return Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.shade100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.red.shade300, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red.shade700,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              errorMsg.message,
              textAlign: TextAlign.left,
              style: TextStyle(
                color: Colors.red.shade800,
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildProductListBubble(BuildContext context, bool isDark, double maxWidth) {
    final prodMsg = widget.chatMessage as ProductListMessage;


    late Color messageBoxColor;
    late Color messageTextColor;

    if (isDark) {
      messageBoxColor = Colors.purpleAccent.shade400;
      messageTextColor = Colors.white;
    } else {
      messageBoxColor = Colors.purple.shade100;
      messageTextColor = Colors.purple.shade900;
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(Icons.support_agent, size: 28, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: BotChatBubbleWithTail(
                  backgroundColor: messageBoxColor,
                  borderColor: Colors.grey.withOpacity(isDark ? 0.2 : 0.1),
                  borderRadius: 12,
                  child: Text(
                    prodMsg.message,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: messageTextColor,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(prodMsg.products.length, (index) {
              return _buildProductCard(prodMsg.products[index], isDark);
            }),
          )
        ],
      ),
    );
  }


  Widget _buildProductDetailBubble(BuildContext context, bool isDark, double maxWidth) {
    final detailMsg = widget.chatMessage as ProductDetailMessage;
    final product = detailMsg.productDetail;


    late Color messageBoxColor;
    late Color messageTextColor;

    if (isDark) {
      messageBoxColor = Colors.purpleAccent.shade400;
      messageTextColor = Colors.white;
    } else {
      messageBoxColor = Colors.purple.shade100;
      messageTextColor = Colors.purple.shade900;
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          if (detailMsg.message.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Icon(Icons.support_agent, size: 28, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: BotChatBubbleWithTail(
                    backgroundColor: messageBoxColor,
                    borderColor: Colors.grey.withOpacity(isDark ? 0.2 : 0.1),
                    borderRadius: 12,
                    child: Text(
                      detailMsg.message,
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: messageTextColor,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          if (detailMsg.message.isNotEmpty)
            const SizedBox(height: 8),

          _buildProductCard(product, isDark),
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductItem product, bool isDark) {
    final isHot = product.isHot;
    final hasStock = product.stock > 0;


    late Color cardBackground;
    late Color textPrimary;
    late Color textSecondary;
    late Color nameTextColor;
    late Color borderColor;

    if (isDark) {
      cardBackground = Colors.grey.shade900;
      textPrimary = Colors.white;
      textSecondary = Colors.white;
      nameTextColor = Colors.white;
      borderColor = Colors.grey.shade700;
    } else {
      cardBackground = Colors.grey.shade50;
      textPrimary = Colors.grey.shade900;
      textSecondary = Colors.grey.shade600;
      nameTextColor = Colors.grey.shade900;
      borderColor = Colors.grey.shade200;
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Container(
                width: 75,
                height: 75,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  image: DecorationImage(
                    image: NetworkImage(product.thumbnail.source ?? ''),
                    fit: BoxFit.cover,
                  ),
                  border: Border.all(color: borderColor),
                ),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: nameTextColor,
                            ),
                          ),
                        ),
                        if (isHot)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'HOT',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    Row(
                      children: [
                        Icon(Icons.star, size: 14, color: Colors.orange[700]),
                        const SizedBox(width: 3),
                        Text(
                          '${product.averageScore.toStringAsFixed(1)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '(${product.averageScore > 0 ? product.averageScore.toStringAsFixed(0) : '0'} reviews)',
                          style: TextStyle(fontSize: 11, color: textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),

                    Text(
                      '${(product.price).toStringAsFixed(0)}đ',
                      style: TextStyle(
                        color: Colors.red[600],
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            children: [

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade800 : Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Size: ${product.size}',
                  style: TextStyle(fontSize: 11, color: textSecondary),
                ),
              ),
              const SizedBox(width: 6),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade800 : Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  product.gender,
                  style: TextStyle(fontSize: 11, color: textSecondary),
                ),
              ),
              const Spacer(),

              Tooltip(
                message: '${product.stock} in stock',
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: hasStock 
                      ? (isDark ? Colors.green.shade900 : Colors.green[100])
                      : (isDark ? Colors.red.shade900 : Colors.red[100]),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: hasStock ? Colors.green[400]! : Colors.red[400]!,
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    hasStock ? 'Còn: ${product.stock}' : 'Hết hàng',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _buildOrderDetailBubble(BuildContext context, bool isDark, double maxWidth) {
    final orderMsg = widget.chatMessage as OrderDetailMessage;


    print(' OrderDetailMessage - Code: ${orderMsg.orderCode}, Total: ${orderMsg.totalAmount}, Items: ${orderMsg.items.length}');


    late Color messageBoxColor;
    late Color messageTextColor;
    late Color headerBoxColor;
    late Color headerTextColor;
    late Color cardBackground;
    late Color cardBorderColor;
    late Color badgeBackground;
    late Color badgeTextColor;

    if (isDark) {
      messageBoxColor = Colors.purpleAccent.shade400;
      messageTextColor = Colors.white;
      headerBoxColor = Colors.purpleAccent.shade700;
      headerTextColor = Colors.white;
      cardBackground = Colors.grey.shade900;
      cardBorderColor = Colors.grey.shade700;
      badgeBackground = Colors.grey.shade800;
      badgeTextColor = Colors.grey.shade100;
    } else {
      messageBoxColor = Colors.purple.shade100;
      messageTextColor = Colors.purple.shade900;
      headerBoxColor = Colors.purple.shade300;
      headerTextColor = Colors.white;
      cardBackground = Colors.grey.shade50;
      cardBorderColor = Colors.grey.shade200;
      badgeBackground = Colors.grey.shade200;
      badgeTextColor = Colors.grey.shade700;
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(Icons.support_agent, size: 28, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: BotChatBubbleWithTail(
                  backgroundColor: headerBoxColor,
                  borderColor: Colors.grey.withOpacity(isDark ? 0.2 : 0.1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Thông tin đơn hàng của bạn',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: headerTextColor,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Mã đơn: ${orderMsg.orderCode}',
                        style: TextStyle(
                          color: headerTextColor,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),


          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(
              orderMsg.items.length,
              (index) => _buildOrderItemCard(
                orderMsg.items[index],
                isDark,
                maxWidth - 20,
                cardBackground,
                cardBorderColor,
                badgeBackground,
                badgeTextColor,
              ),
            ),
          ),

          const SizedBox(height: 12),


          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardBorderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Row(
                  children: [
                    Text(
                      'Trạng thái:',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusColor(orderMsg.status, isDark),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _getStatusText(orderMsg.status),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Divider(
                  color: cardBorderColor,
                  height: 1,
                  thickness: 0.5,
                ),
                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tổng cộng:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    Text(
                      _formatCurrency(orderMsg.totalAmount),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildOrderItemCard(
    OrderItem item,
    bool isDark,
    double maxWidth,
    Color cardBackground,
    Color cardBorderColor,
    Color badgeBackground,
    Color badgeTextColor,
  ) {
    final product = item.product;
    final imageUrl = product.media.isNotEmpty ? product.media[0].source : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: cardBorderColor),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: imageUrl.isEmpty
                      ? Center(
                          child: Icon(
                            Icons.image_not_supported,
                            color: badgeTextColor,
                            size: 30,
                          ),
                        )
                      : CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Center(
                            child: SizedBox(
                              width: 30,
                              height: 30,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isDark ? Colors.white : Colors.purple,
                                ),
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) => Center(
                            child: Icon(
                              Icons.error_outline,
                              color: Colors.red[400],
                              size: 24,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 10),


              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: isDark ? Colors.white : Colors.grey.shade900,
                      ),
                    ),
                    const SizedBox(height: 6),


                    Text(
                      'Số lượng: ${item.quantity} × ${_formatCurrency(item.price)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade300 : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),


                    Text(
                      'Thành tiền: ${_formatCurrency(item.quantity * item.price)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),


          Row(
            children: [

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBackground,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: cardBorderColor,
                    width: 0.5,
                  ),
                ),
                child: Text(
                  'Size: ${product.size}',
                  style: TextStyle(
                    fontSize: 10,
                    color: badgeTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),


              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBackground,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: cardBorderColor,
                    width: 0.5,
                  ),
                ),
                child: Text(
                  product.gender,
                  style: TextStyle(
                    fontSize: 10,
                    color: badgeTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const Spacer(),


              if (product.productCode.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBackground,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: cardBorderColor,
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    product.productCode,
                    style: TextStyle(
                      fontSize: 10,
                      color: badgeTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }


  String _formatCurrency(int amount) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    return '${formatter.format(amount)}đ';
  }


  Color _getStatusColor(String status, bool isDark) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'chờ xác nhận':
        return Colors.orange[600]!;
      case 'processing':
      case 'đang xử lý':
        return Colors.blue[600]!;
      case 'shipped':
      case 'đã gửi':
        return Colors.indigo[600]!;
      case 'delivered':
      case 'đã giao':
        return Colors.green[600]!;
      case 'cancelled':
      case 'đã hủy':
        return Colors.red[600]!;
      default:
        return isDark ? Colors.grey[700]! : Colors.grey[400]!;
    }
  }


  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Chờ xác nhận';
      case 'processing':
        return 'Đang xử lý';
      case 'shipped':
        return 'Đã gửi';
      case 'delivered':
        return 'Đã giao';
      case 'cancelled':
        return 'Đã hủy';
      default:
        return status;
    }
  }
}


class BotChatBubbleWithTail extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final Color borderColor;
  final double borderRadius;

  const BotChatBubbleWithTail({
    super.key,
    required this.child,
    required this.backgroundColor,
    required this.borderColor,
    this.borderRadius = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(borderRadius),
              topRight: Radius.circular(borderRadius),
              bottomLeft: Radius.zero,
              bottomRight: Radius.circular(borderRadius),
            ),
            border: Border.all(color: borderColor),
          ),
          child: child,
        ),

        Positioned(
          left: 0,
          bottom: 0,
          child: CustomPaint(
            size: const Size(12, 10),
            painter: _BubbleTailPainter(backgroundColor, borderColor),
          ),
        ),
      ],
    );
  }
}


class _BubbleTailPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;

  _BubbleTailPainter(this.backgroundColor, this.borderColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;


    final path = Path();
    path.moveTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(_BubbleTailPainter oldDelegate) => false;
}
