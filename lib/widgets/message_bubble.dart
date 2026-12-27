import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../models/message.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMine,
    this.onLongPress,
    this.onImageTap,
  });

  final Message message;
  final bool isMine;
  final VoidCallback? onLongPress;
  final VoidCallback? onImageTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isMine
        ? (isDark ? AppTheme.outgoingDark : AppTheme.outgoingLight)
        : (isDark ? AppTheme.incomingDark : AppTheme.incomingLight);
    final textColor = isDark ? Colors.white : Colors.black87;
    final metaColor = isMine
        ? (isDark ? const Color(0xFF8FB6DB) : const Color(0xFF4A8BD1))
        : (isDark ? Colors.white54 : Colors.black45);

    final radius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: Radius.circular(isMine ? 16 : 4),
      bottomRight: Radius.circular(isMine ? 4 : 16),
    );

    final meta = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message.edited)
          Text('edited ', style: TextStyle(fontSize: 11, color: metaColor)),
        Text(
          Fmt.messageTime(message.createdAt),
          style: TextStyle(fontSize: 11, color: metaColor),
        ),
        if (isMine) ...[
          const SizedBox(width: 3),
          Icon(
            message.read ? Icons.done_all : Icons.done,
            size: 15,
            color: metaColor,
          ),
        ],
      ],
    );

    final isImage = message.type == MessageType.image;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
          ),
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          padding: isImage
              ? const EdgeInsets.all(3)
              : const EdgeInsets.fromLTRB(12, 8, 10, 6),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: isImage
              ? _imageBody(radius, textColor, meta)
              : Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 8,
                  children: [
                    Text(
                      message.text,
                      style: TextStyle(fontSize: 16, color: textColor),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: meta,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _imageBody(BorderRadius radius, Color textColor, Widget meta) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onImageTap,
          child: ClipRRect(
            borderRadius: radius,
            child: Hero(
              tag: message.id,
              child: CachedNetworkImage(
                imageUrl: message.imageUrl,
                fit: BoxFit.cover,
                width: 260,
                height: 260,
                placeholder: (_, _) => const SizedBox(
                  width: 260,
                  height: 260,
                  child: Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (_, _, _) => const SizedBox(
                  width: 260,
                  height: 120,
                  child: Center(child: Icon(Icons.broken_image_outlined)),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(9, 6, 7, 3),
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 8,
            children: [
              if (message.text.isNotEmpty)
                Text(message.text,
                    style: TextStyle(fontSize: 16, color: textColor)),
              meta,
            ],
          ),
        ),
      ],
    );
  }
}
