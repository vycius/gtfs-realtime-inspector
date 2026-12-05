import 'package:flutter/material.dart';
import 'package:highlight/highlight.dart' show Node, highlight;
import 'package:highlight/languages/json.dart';

bool _registered = false;

void _ensureJson() {
  if (_registered) return;
  highlight.registerLanguage('json', json);
  _registered = true;
}

class JsonTheme {
  final Color background;
  final Color plain;
  final Map<String, Color> colors;

  const JsonTheme({
    required this.background,
    required this.plain,
    required this.colors,
  });
}

const jsonLightTheme = JsonTheme(
  background: Color(0xFFFFFFFF),
  plain: Color(0xFF24292E),
  colors: {
    'string': Color(0xFF032F62),
    'number': Color(0xFF005CC5),
    'literal': Color(0xFF005CC5),
    'attr': Color(0xFF6F42C1),
    'punctuation': Color(0xFF24292E),
  },
);

const jsonDarkTheme = JsonTheme(
  background: Color(0xFF2B2B2B),
  plain: Color(0xFFA9B7C6),
  colors: {
    'string': Color(0xFF6A8759),
    'number': Color(0xFF6897BB),
    'literal': Color(0xFFCC7832),
    'attr': Color(0xFF9876AA),
    'punctuation': Color(0xFFA9B7C6),
  },
);

class JsonView extends StatelessWidget {
  final String source;
  final JsonTheme theme;

  const JsonView({super.key, required this.source, required this.theme});

  @override
  Widget build(BuildContext context) {
    _ensureJson();
    final nodes = highlight.parse(source, language: 'json').nodes ?? const <Node>[];
    return Padding(
      padding: const EdgeInsets.all(8),
      child: SelectableText.rich(
        TextSpan(
          style: TextStyle(fontFamily: 'monospace', color: theme.plain, fontSize: 13, height: 1.4),
          children: [for (final node in nodes) _span(node)],
        ),
      ),
    );
  }

  TextSpan _span(Node node) {
    final color = theme.colors[node.className] ?? theme.plain;
    if (node.value != null) {
      return TextSpan(text: node.value, style: TextStyle(color: color));
    }
    return TextSpan(
      style: TextStyle(color: color),
      children: [for (final child in node.children ?? const <Node>[]) _span(child)],
    );
  }
}
