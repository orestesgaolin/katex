// Behavior ported from KaTeX 0.18.x–0.19.1. Every expectation here was checked
// against KaTeX 0.19.1 (`reference/node_modules/katex`) with the same input.
import 'dart:async';

import 'package:katex_dart/katex_dart.dart';
import 'package:katex_dart/src/ast/parse_node.dart';
import 'package:katex_dart/src/parse/parse_tree.dart';
import 'package:katex_dart/src/parse/settings.dart';
import 'package:katex_dart/src/svg/svg_serializer.dart' show defaultFontSize;
import 'package:test/test.dart';

List<ParseNode> parse(String tex, {bool displayMode = false, Object strict = false}) =>
    parseTree(tex, Settings(displayMode: displayMode, trust: true, strict: strict));

Matcher throwsParseError(String message) =>
    throwsA(isA<ParseError>().having((e) => e.toString(), 'message', contains(message)));

void main() {
  group('reflectbox / mapsfrom (0.18.7)', () {
    test(r'\mapsfrom keeps relation spacing on both sides like \mapsto', () {
      // The reflected arrow has the same width as ↦, so the two expressions
      // must be equally wide; before the spacing fix the thick space after the
      // relation was lost (0.278em narrower).
      final from = renderToBox(r'a \mapsfrom b');
      final to = renderToBox(r'a \mapsto b');
      expect(from.width, closeTo(to.width, 1e-9));
    });

    test('↤ is an alias of \\mapsfrom', () {
      expect(renderToSvg('a ↤ b'), renderToSvg(r'a \mapsfrom b'));
    });

    test(r'\reflectbox mirrors its content about its own center in SVG', () {
      // KaTeX: `.reflectbox { transform: scaleX(-1) }` about the span center,
      // i.e. x' = width - x, so the reflected glyphs stay inside the same box.
      final box = renderToBox(r'\reflectbox{abc}');
      final svg = renderToSvg(r'\reflectbox{abc}');
      final match = RegExp(r'transform="matrix\(-1,0,0,1,([0-9.]+),0\)"').firstMatch(svg);
      expect(match, isNotNull, reason: svg);
      expect(double.parse(match!.group(1)!), closeTo(box.width * defaultFontSize, 0.01));
      expect(renderToSvg(r'\text{abc}'), isNot(contains('matrix(-1')));
    });

    test(r'\mathreflectbox parses its argument in math mode', () {
      final node = parse(r'\mathreflectbox{x^2}').single as ReflectboxNode;
      expect(node.body, isA<OrdGroupNode>());
      expect((node.body as OrdGroupNode).body.single, isA<SupSubNode>());
    });
  });

  group('parser fixes', () {
    test(r'braced delimiter argument: \big{(} (0.18.3)', () {
      final nodes = parse(r'\big{(}x\Big{]}');
      expect(nodes.whereType<DelimsizingNode>().map((n) => n.delim), ['(', ']']);
    });

    test(r'\char accepts U+10FFFF and rejects beyond (0.18.5)', () {
      final ord = parse(r'\char"10FFFF').single as TextOrdNode;
      expect(ord.text.runes.single, 0x10FFFF);
      expect(() => parse(r'\char"110000'), throwsParseError('invalid code point'));
    });

    test('invalid environment names are ParseErrors (0.18.4)', () {
      expect(
        () => parse(r'\begin{\alpha}a\end{\alpha}'),
        throwsA(isA<ParseError>()),
      );
      expect(() => parse(r'\begin{mat rix}a\end{mat rix}'), throwsParseError('No such environment: mat rix'));
    });

    test('alignedat column count must be a positive integer', () {
      for (final arg in ['x', '0']) {
        expect(
          () => parse('\\begin{alignedat}{$arg}a\\end{alignedat}', displayMode: true),
          throwsParseError('Number of columns should be a positive integer'),
        );
      }
    });

    test(r'\htmlData supports {,} as an escaped comma (0.18.1)', () {
      final node = parse(r'\htmlData{a=1{,}2, b=3}{x}').single as HtmlNode;
      expect(node.attributes, {'data-a': '1,2', 'data-b': '3'});
    });

    test('raw arguments keep a literal % (0.19.1)', () {
      final node = parse(r'\htmlClass{a%b}{x}').single as HtmlNode;
      expect(node.attributes['class'], 'a%b');
      // % is still a comment outside the argument.
      expect(parse(r'\htmlClass{a}{x} y % comment').whereType<MathOrdNode>(), hasLength(1));
    });

    test(r'\url restores the caller catcodes for ~ and %', () {
      final nodes = parse(r'\url{a%b~c} d % comment');
      expect((nodes.first as HrefNode).href, 'a%b~c');
      expect(nodes.whereType<MathOrdNode>().map((n) => n.text), ['d']);
    });
  });

  group('array trailing rows (0.18.6 / 0.18.8)', () {
    int rows(String tex) => (parse(tex, displayMode: true).single as ArrayNode).body.length;

    test('numbered align keeps a final row ended with \\\\', () {
      expect(rows(r'\begin{align}a\\\end{align}'), 2);
    });
    test('a manually tagged empty final row is kept', () {
      expect(rows(r'\begin{align}a\\ \tag{2}\end{align}'), 2);
    });
    test('unnumbered environments still drop the empty final row', () {
      expect(rows(r'\begin{align*}a\\\end{align*}'), 1);
      expect(rows(r'\begin{aligned}a\\\end{aligned}'), 1);
    });
  });

  group('strict reporting (0.18.11 / 0.19.0)', () {
    test('missing character metrics report symbolNotInFont', () {
      expect(
        () => renderToBox(r'\char"2603', options: const KatexOptions(strict: 'error')),
        throwsParseError(
          "No character metrics for '☃' in style 'Main-Regular' and mode 'math' [symbolNotInFont]",
        ),
      );
      expect(() => renderToBox(r'\char"2603'), returnsNormally);
    });

    test('a strict function returning null now warns instead of ignoring', () {
      final codes = <String>[];
      Object? strict(String code, String msg, Object? token) {
        codes.add(code);
        return null;
      }

      final printed = <String>[];
      runZonedPrint(() => renderToBox(r'\char"2603', options: KatexOptions(strict: strict)), printed);
      expect(codes, ['symbolNotInFont']);
      expect(printed.single, contains("strict mode is set to 'warn'"));
    });

    test('unrecognized and math-mode Unicode are reported at parse time', () {
      expect(() => parse('☃', strict: 'error'), throwsParseError('[unknownSymbol]'));
      expect(() => parse('中', strict: 'error'), throwsParseError('[unicodeTextInMathMode]'));
      expect(() => parse(r'\text{中}', strict: 'error'), returnsNormally);
    });
  });
}

/// Runs [body], collecting anything it prints into [out].
void runZonedPrint(void Function() body, List<String> out) {
  Zone.current.fork(specification: ZoneSpecification(print: (self, parent, zone, line) => out.add(line))).run(body);
}
