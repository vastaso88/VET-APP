import 'package:flutter/painting.dart' show NetworkImageLoadException;
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/shared/maps/map_tiles.dart';

void main() {
  testWidgets('the map tiles are asked for with our own name, not the library one', (tester) async {
    final layer = quokkaTileLayer(urlTemplate: 'https://tile.example.com/{z}/{x}/{y}.png');

    expect(layer.tileProvider.headers['User-Agent'], kMapUserAgent);
    expect(kMapUserAgent, startsWith('Quokka'));
  });

  testWidgets('a tile that fails is reported, never silently', (tester) async {
    final layer = quokkaTileLayer(urlTemplate: 'https://tile.example.com/{z}/{x}/{y}.png');

    expect(layer.errorTileCallback, isNotNull);
  });

  test('the log line for a failed tile has the status but never the tile address', () {
    final line = describeTileError(
      NetworkImageLoadException(
        statusCode: 403,
        uri: Uri.parse('https://tile.example.com/16/34800/23400.png'),
      ),
    );

    expect(line, contains('HTTP 403'));
    expect(line, isNot(contains('tile.example.com')));
    expect(line, isNot(contains('34800')));
  });
}
