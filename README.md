# Flutter – Versão Otimizada 🚀

Projeto Flutter refatorado a partir da **versão propositalmente quebrada** fornecida na Aula 11, com o objetivo de demonstrar boas práticas de performance.

---

## Problemas identificados na versão original

| # | Arquivo | Problema | Impacto |
|---|---------|----------|---------|
| 1 | `broken_list_page.dart` | `SingleChildScrollView` + `Column` com 200 filhos | Todos os 200 widgets são construídos e mantidos em memória de uma vez |
| 2 | `broken_grid_page.dart` | `GridView.count(children: [...])` com lista pré-gerada | O mesmo problema: todos os 200 tiles são renderizados imediatamente |
| 3 | Ambos | `Image.network('https://picsum.photos/800/600')` — mesma URL para todos | Cache de imagem não funciona de forma eficaz; sem feedback visual durante o carregamento |
| 4 | `main.dart` | `StatefulWidget` no topo com `counter` sem uso real; navega com `runApp()` | `runApp()` substitui toda a árvore de widgets — navegação incorreta e destrutiva |
| 5 | `main.dart` | `MyApp` como `StatefulWidget` sem necessidade | Redesenha desnecessariamente a raiz da árvore |

---

## Melhorias aplicadas

### 1. `ListView.builder` e `GridView.builder` (lazy rendering)

**Antes**
```dart
// broken_list_page.dart
SingleChildScrollView(
  child: Column(
    children: items.map((i) { ... }).toList(), // 200 widgets de uma vez
  ),
)
```

**Depois**
```dart
// optimized_list_page.dart
ListView.builder(
  itemCount: 200,
  itemBuilder: (context, i) { ... }, // constrói apenas o que está visível
)
```

> `ListView.builder` e `GridView.builder` são **lazy**: só constroem o widget quando ele entra na viewport. Com 200 itens pesados (imagens), isso reduz drasticamente o uso de memória e o tempo de build inicial.

---

### 2. URLs únicas por item (`picsum.photos/seed/N/...`)

**Antes**
```dart
Image.network('https://picsum.photos/800/600') // mesma URL para todos
```

**Depois**
```dart
Image.network('https://picsum.photos/seed/$i/400/300') // URL única por item
```

> Usar URLs distintas por item permite que o cache HTTP funcione corretamente. Além disso, reduzir o tamanho da imagem de `800×600` para `400×300` diminui o consumo de banda e o tempo de decodificação.

---

### 3. Placeholder e tratamento de erro nas imagens

**Antes:** sem placeholder — a lista "pula" durante o carregamento das imagens.

**Depois:**
```dart
Image.network(
  url,
  frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
    if (wasSynchronouslyLoaded || frame != null) return child;
    return Container(
      height: 200,
      color: Colors.grey[300],
      child: const Center(child: CircularProgressIndicator()),
    );
  },
  errorBuilder: (context, _, __) => /* ícone de imagem quebrada */,
)
```

> Evita *Cumulative Layout Shift* (CLS): a área da imagem já tem tamanho reservado antes do carregamento terminar. O `errorBuilder` garante que falhas de rede não quebrem a UI.

---

### 4. `addAutomaticKeepAlives: false`, `addRepaintBoundaries: true` e `cacheWidth`

```dart
ListView.builder(
  addAutomaticKeepAlives: false, // libera memória de itens fora da tela
  addRepaintBoundaries: true,    // isola repaints por item (automático)
  itemBuilder: (context, i) {
    return Image.network(
      url,
      cacheWidth: 800, // limita o bitmap decodificado em memória
      ...
    );
  },
)
```

> `addAutomaticKeepAlives: false` é seguro para listas sem estado interno por item e elimina o overhead de manter widgets vivos fora da viewport. `addRepaintBoundaries: true` já envolve cada item automaticamente com um `RepaintBoundary` — **não é necessário adicioná-lo manualmente dentro do `itemBuilder`**, o que foi corrigido na versão do grid. `cacheWidth` reduz o uso de RAM ao decodificar a imagem em uma resolução limitada, sem impacto visual perceptível.

---

### 5. Navegação com `Navigator.push` em vez de `runApp()`

**Antes**
```dart
onTap: () => runApp(BrokenListPage()), // destrói e recria toda a árvore!
```

**Depois**
```dart
onTap: () => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => const OptimizedListPage()),
),
```

> `runApp()` é para iniciar o app, não para navegar. Chamá-lo para navegação descarta completamente a árvore anterior e reinicia o framework — comportamento incorreto e custoso.

---

### 6. `MyApp` convertido para `StatelessWidget`

**Antes:** `MyApp` era `StatefulWidget` com um `counter` que nunca afetava o build.

**Depois:** `StatelessWidget` puro — sem overhead de gerenciamento de estado desnecessário. O `HomePage` é `const`, evitando reconstruções.

---

### 7. Migração para Material 3 + `ColorScheme.fromSeed`

```dart
theme: ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
  useMaterial3: true,
),
```

> `primarySwatch` foi depreciado. Usar `ColorScheme.fromSeed` com `useMaterial3: true` é a forma moderna e garante compatibilidade com versões futuras do Flutter.

---

## Resumo das melhorias

| Melhoria | Benefício |
|----------|-----------|
| `ListView/GridView.builder` | Lazy rendering — só constrói o que está visível |
| URLs únicas por item | Cache HTTP eficiente; imagens menores |
| Placeholder + errorBuilder | UX melhor; sem layout shift |
| `addAutomaticKeepAlives: false` | Menos memória consumida |
| `addRepaintBoundaries: true` (automático) | Repaints isolados — sem `RepaintBoundary` manual duplicado |
| `cacheWidth` nas imagens | Bitmap decodificado com menor uso de RAM |
| `Navigator.push` | Navegação correta sem destruir a árvore |
| `StatelessWidget` + `const` | Menos rebuilds desnecessários |
| Material 3 | API moderna e sem depreciações |
| `pubspec.yaml` corrigido | Nome e descrição atualizados para a versão otimizada |
| `.gitignore` na raiz | Arquivos gerados e de build excluídos do repositório |

---

## Como executar

```bash
flutter pub get
flutter run
```

Requer Flutter SDK `>=3.0.0`.
