import 'package:flutter/material.dart';
import 'package:lecle_flutter_link_preview/lecle_flutter_link_preview.dart';

class LinkPreviewWidget extends StatelessWidget {
  final String url;
  final bool isMyMessage;

  const LinkPreviewWidget({
    Key? key,
    required this.url,
    required this.isMyMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FlutterLinkPreview(
      url: url,
      builder: (info) {
        if (info is WebInfo) {
          // No title/description → just show plain text
          if (info.title == null && info.description == null) {
            return Text(
              url,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: isMyMessage ? Colors.black : Colors.white,
              ),
            );
          }

          // Rich Preview UI
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 58,
                width: 57,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: info.image != null
                      ? Image.network(
                          info.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return SizedBox(
                              height: 58,
                              width: 57,
                              child: Icon(Icons.link),
                            );
                          },
                        )
                      : SizedBox(
                          height: 58,
                          width: 57,
                          child: Icon(Icons.link),
                        ),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (info.title != null)
                      Text(
                        info.title!,
                        maxLines: info.description != null ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    // if (info.image == null) const SizedBox(height: 5),
                    if (info.description != null)
                      Text(
                        info.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color.fromRGBO(68, 68, 68, 1),
                          fontSize: 9,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        }

        // While loading
        return const Padding(
          padding: EdgeInsets.all(8.0),
          child: SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      titleStyle: TextStyle(
        color: isMyMessage ? Colors.black : Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
