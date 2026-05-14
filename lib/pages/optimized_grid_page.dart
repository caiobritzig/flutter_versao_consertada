import 'package:flutter/material.dart';

class OptimizedGridPage extends StatelessWidget {
  const OptimizedGridPage({super.key});

  static const int _itemCount = 200;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BOA — GridView.builder')),
      body: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: _itemCount,
        // addAutomaticKeepAlives: false — não mantém widgets fora da tela vivos
        addAutomaticKeepAlives: false,
        addRepaintBoundaries: true,
        padding: const EdgeInsets.all(8),
        itemBuilder: (context, i) {
          // addRepaintBoundaries: true já envolve cada item automaticamente;
          // não é necessário RepaintBoundary manual aqui.
          return Container(
            color: Colors.pinkAccent,
            child: Column(
              children: [
                Expanded(
                  child: Image.network(
                    // seed único por item: imagens distintas, sem flickering
                    'https://picsum.photos/seed/grid$i/400/400',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    // cacheWidth: limita o bitmap decodificado a 400px lógicos
                    // (2× a largura aproximada de cada célula do grid em telas de alta densidade).
                    cacheWidth: 400,
                    frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                      if (wasSynchronouslyLoaded || frame != null) return child;
                      return Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                    errorBuilder: (context, _, __) => Container(
                      color: Colors.grey[400],
                      child: const Icon(Icons.broken_image),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text('Item $i'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
