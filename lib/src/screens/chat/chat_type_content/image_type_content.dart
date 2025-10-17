import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:page_transition/page_transition.dart';
import 'package:whoxachat/model/chatdetails/single_chat_list_model.dart';
import 'package:whoxachat/src/global/global.dart';
import 'package:whoxachat/src/screens/chat/imageView.dart';

class ImageMessageBubble extends StatelessWidget {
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

  /// NEW: Highlight support
  final bool highlighted;
  final Color highlightColor;

  const ImageMessageBubble({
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
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        PageTransition(
                          curve: Curves.linear,
                          type: PageTransitionType.rightToLeft,
                          child: ImageView(image: data.url!, userimg: ""),
                        ),
                      );
                    },
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(7),
                          topRight: Radius.circular(7),
                          bottomRight:
                              Radius.circular(data.myMessage == false ? 7 : 0),
                          bottomLeft:
                              Radius.circular(data.myMessage == false ? 0 : 7),
                        ),
                        color:
                            data.myMessage == false ? grey1Color : chatownColor,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(7),
                            topRight: Radius.circular(7),
                            bottomRight: Radius.circular(
                                data.myMessage == false ? 7 : 0),
                            bottomLeft: Radius.circular(
                                data.myMessage == false ? 0 : 7),
                          ),
                          child: Stack(
                            children: [
                              CachedNetworkImage(
                                imageUrl: data.url!,
                                imageBuilder: (context, imageProvider) => Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          image: imageProvider,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                placeholder: (context, url) => const Center(
                                  child: CupertinoActivityIndicator(),
                                ),
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.error),
                                fit: BoxFit.cover,
                              ),
                              data.myMessage == false
                                  ? const SizedBox.shrink()
                                  : Positioned(
                                      bottom: 3,
                                      right: 3,
                                      child: Icon(
                                        Icons.done_all,
                                        color:
                                            data.messageRead.toString() == "1"
                                                ? chatownColor
                                                : Colors.grey.shade400,
                                        size: 15,
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ),
                    ),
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
              bottom: 20,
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
