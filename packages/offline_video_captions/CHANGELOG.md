## Unreleased

- Add `CaptionWorker.startTranslator` and `CaptionWorker.translate` to translate cues recognized elsewhere, such as by a remote speech service.
- Add `CaptionSession.paused` to suspend scheduling and abandon in-flight work while captions are not visible, keeping cached windows for resume.

## 0.1.0

- Schedule offline captions against a media clock, including look-ahead, seek cancellation and cues that span windows.
- Run caller-supplied recognition and optional translation on a dedicated isolate. Batch phrases by language pair and retain up to two loaded translators.
- Discover compatible public model snapshots, verify downloads and reopen installed models offline.
