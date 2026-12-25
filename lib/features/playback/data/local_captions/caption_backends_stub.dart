import 'package:offline_video_captions/offline_video_captions.dart';

CaptionRecognizer createSherpaRecognizer(
  LocalCaptionModel model,
  String directory,
  CaptionOptions options,
) => throw UnsupportedError('Native speech recognition required');

CaptionTranslator createMarianTranslator(
  LocalCaptionModel model,
  String directory,
  CaptionOptions options,
) => throw UnsupportedError('Native translation required');
