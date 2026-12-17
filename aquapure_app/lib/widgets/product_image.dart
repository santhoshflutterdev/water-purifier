import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ProductImageWidget extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;

  const ProductImageWidget({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.startsWith('data:image')) {
      final commaIndex = imageUrl.indexOf(',');
      if (commaIndex != -1) {
        try {
          final bytes = base64Decode(imageUrl.substring(commaIndex + 1));
          return Image.memory(
            bytes,
            fit: fit,
            errorBuilder: (_, _, _) => const Center(
              child: Icon(Icons.water_drop_outlined, size: 36),
            ),
          );
        } catch (_) {}
      }
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      placeholder: (_, _) => const Center(
        child: Icon(Icons.water_drop_outlined, size: 36),
      ),
      errorWidget: (_, _, _) => const Center(
        child: Icon(Icons.water_drop_outlined, size: 36),
      ),
    );
  }
}
