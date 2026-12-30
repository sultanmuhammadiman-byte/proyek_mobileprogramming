import 'package:flutter/material.dart';

// Widget bantu untuk Image.network dengan indikator loading dan penanganan error.
class GambarMenu extends StatelessWidget {
  final String url;
  final double? size;
  final BoxFit fit;

  const GambarMenu(this.url, {super.key, this.size, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      width: size,
      height: size,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return SizedBox(
          width: size,
          height: size,
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stack) => Container(
        width: size,
        height: size,
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported, color: Colors.grey),
      ),
    );
  }
}
