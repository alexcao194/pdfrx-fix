import 'dart:typed_data';

import 'package:pdfrx_engine/pdfrx_engine.dart';
import 'package:test/test.dart';

void main() {
  late Future<Uint8List> Function(String name)? originalLoadAsset;

  setUp(() {
    originalLoadAsset = Pdfrx.loadAsset;
  });

  tearDown(() {
    Pdfrx.loadAsset = originalLoadAsset;
  });

  test('standard asset resolver maps ArialMT to the Arial placeholder asset', () async {
    const fontBytes = [0, 1, 2, 3];
    String? loadedAsset;
    Pdfrx.loadAsset = (name) async {
      loadedAsset = name;
      return Uint8List.fromList(fontBytes);
    };

    const resolver = PdfAssetFontResolver();
    final resolution = resolver.resolve(
      const PdfFontQuery(
        face: 'ArialMT',
        weight: 400,
        isItalic: false,
        charset: PdfFontCharset.default_,
        pitchFamily: 0,
      ),
      const PdfFontResolveContext(),
    );

    expect(resolution, isNotNull);
    expect(resolution!.targetFace, 'ArialMT');
    expect(resolution.resolvedFace, 'Arial');
    expect(await resolution.loadData!(), fontBytes);
    expect(loadedAsset, 'assets/fonts/Arial.ttf');
  });

  test('standard asset resolver ignores subset prefixes and chooses bold italic placeholders', () {
    const resolver = PdfAssetFontResolver();
    final resolution = resolver.resolve(
      const PdfFontQuery(
        face: 'ABCDEF+Helvetica-BoldOblique',
        weight: 700,
        isItalic: true,
        charset: PdfFontCharset.default_,
        pitchFamily: 0,
      ),
      const PdfFontResolveContext(),
    );

    expect(resolution, isNotNull);
    expect(resolution!.targetFace, 'ABCDEF+Helvetica-BoldOblique');
    expect(resolution.source.toString(), 'asset:assets/fonts/Arial-BoldItalic.ttf');
  });
}
