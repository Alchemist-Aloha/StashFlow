# webvtt_sprites

Find the thumbnail for a video scrubber position in a WebVTT track. The parser
returns the image URI and pixel rectangle for each cue. It has no runtime
dependencies and works without Flutter.

## Usage

Pass the URI of the **track**, not the video, so relative sheet references
resolve against the correct directory.

```dart
import 'package:webvtt_sprites/webvtt_sprites.dart';

void main() {
  const track = '''
WEBVTT

00:00.000 --> 00:05.000
sheet.jpg#xywh=0,0,160,90

00:05.000 --> 00:10.000
sheet.jpg#xywh=160,0,160,90
''';
  final cues = parseSprites(
    track,
    baseUri: Uri.parse('https://example.org/video/previews.vtt'),
  ).toList();
  final cue = spriteAt(cues, 5);
  // The second thumbnail starts at exactly 5 seconds.
  assert(cue?.uri == Uri.parse('https://example.org/video/sheet.jpg'));
  assert(cue?.x == 160);
}
```

`parseSprites` is lazy. Materialize the result once for repeated lookups.
`spriteAt` scans in track order and returns the first cue where
`start <= seconds < end`, or `null` in a gap. The parser does not fetch or
inspect images. Validate resolved URIs and redirects before sending credentials.

## Supported track format

- Separate cues with blank lines. An optional cue identifier precedes the timing
  line. The `WEBVTT` header is optional. Header metadata, `NOTE`, `STYLE`, and
  `REGION` blocks are skipped through the next blank line.
- Times use `mm:ss` or `hh:mm:ss`, optionally with fractional seconds. The end
  must be later than the start. Cue settings following the end time are ignored.
- Use one image reference per cue: `URI#xywh=x,y,w,h`. Coordinates are unsigned
  integer pixels from the top left. Width and height must be positive. Times,
  coordinates and rectangle edges must be finite. Multiple sheets, absolute
  URLs and relative references are supported.
- Invalid cues are skipped. Pass `strict: true` to throw a `FormatException`
  during iteration instead. This is not a general WebVTT validator or subtitle
  renderer. It does not apply timestamp maps or verify image bounds.

Run the [example](example/example.dart) with `dart run example/example.dart`.

## License

[GNU General Public License, version 3](LICENSE).
