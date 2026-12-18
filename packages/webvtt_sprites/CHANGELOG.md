## 0.1.0

- Parse WebVTT thumbnail cues into timed pixel rectangles and resolve sprite sheet URLs against the track URI.
- Skip malformed cues by default or report them with strict parsing.
- Look up the first matching sprite at a given playback time with `spriteAt`.
