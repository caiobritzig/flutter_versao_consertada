import 'package:flutter/material.dart';

class OptimizedListPage extends StatelessWidget {
  const OptimizedListPage({super.key});

  static const int _itemCount = 200;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BOA — ListView.builder')),
      body: ListView.builder(
        itemCount: _itemCount,
        // addAutomaticKeepAlives: false evita manter itens fora da tela em memória
        addAutomaticKeepAlives: false,
        addRepaintBoundaries: true,
        itemBuilder: (context, i) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Imagem com dimensões fixas: evita layout thrashing
                Image.network(
                  'https://picsum.photos/seed/$i/400/300',
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  // cacheWidth: limita o bitmap decodificado a 800px lógicos
                  // (2× a largura de exibição para telas de alta densidade).
                  // Reduz uso de RAM sem perda de qualidade visual perceptível.
                  cacheWidth: 800,
                  // Placeholder enquanto carrega — evita CLS (Cumulative Layout Shift)
                  frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                    if (wasSynchronouslyLoaded || frame != null) return child;
                    return Container(
                      width: double.infinity,
                      height: 200,
                      color: Colors.grey[300],
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  },
                  // Exibe container cinza em caso de erro
                  errorBuilder: (context, _, __) => Container(
                    width: double.infinity,
                    height: 200,
                    color: Colors.grey[400],
                    child: const Icon(Icons.broken_image, size: 48),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Item $i'),
              ],
            ),
          );
        },
      ),
    );
  }
}
