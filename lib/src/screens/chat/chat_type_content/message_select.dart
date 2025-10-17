import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:whoxachat/model/chatdetails/single_chat_list_model.dart';
import 'package:whoxachat/src/global/global.dart';

class TextMessageBubble extends StatelessWidget {
  final int index;
  final MessageList data;
  final String messageId;
  final bool isMyMessage;
  final bool isRead;
  final bool isPinned;
  final DateTime createdAt;

  final bool selectionMode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  final Widget child;

  /// NEW: Highlight support
  final bool highlighted;
  final Color highlightColor;

  const TextMessageBubble({
    super.key,
    required this.index,
    required this.data,
    required this.messageId,
    required this.isMyMessage,
    required this.isRead,
    required this.isPinned,
    required this.createdAt,
    required this.selectionMode,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
    required this.child,
    this.highlighted = false,
    this.highlightColor = const Color(0x552196F3), // default semi-blue
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        children: [
          Container(
            padding: EdgeInsets.only(
              left: selectionMode ? (!isMyMessage ? 40 : 12) : 12,
              right: 12,
            ),
            color: highlighted ? highlightColor : Colors.transparent,
            child: Column(
              crossAxisAlignment: isMyMessage
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: isMyMessage
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * .6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: isMyMessage
                              ? const BorderRadius.only(
                                  topRight: Radius.circular(15),
                                  topLeft: Radius.circular(15),
                                  bottomLeft: Radius.circular(15),
                                )
                              : const BorderRadius.only(
                                  topLeft: Radius.circular(15),
                                  topRight: Radius.circular(15),
                                  bottomRight: Radius.circular(15),
                                ),
                          color: isMyMessage ? chatownColor : grey1Color,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: child,
                      ),
                      if (isMyMessage)
                        Positioned(
                          bottom: 3,
                          right: 3,
                          child: Icon(
                            Icons.done_all,
                            color: isRead ? Colors.blue : Colors.grey.shade400,
                            size: 15,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: SizedBox(
                    child: timestpa(data.messageRead.toString(),
                        data.createdAt!, data.isStarMessage!,
                        isAlreadyPinned: isPinned),
                  ),
                ),
              ],
            ),
          ),
          if (selectionMode)
            Positioned(
              left: 10,
              bottom: 35,
              child: isSelected
                  ? Container(
                      width: 15.0,
                      height: 15.0,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          25,
                        ),
                        color: bg1,
                        gradient: LinearGradient(
                          colors: [blackColor, black1Color],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Image.asset(
                        "assets/images/right.png",
                      ).paddingAll(3),
                    )
                  : Container(
                      width: 15.0,
                      height: 15.0,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          25,
                        ),
                        border: Border.all(
                          color: black1Color,
                        ),
                        color: bg1,
                      ),
                    ),
            ),
        ],
      ),
    ).paddingOnly(bottom: 15);
  }
}
