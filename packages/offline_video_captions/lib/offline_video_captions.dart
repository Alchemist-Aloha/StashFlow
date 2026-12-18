/// Playback-aware offline captions with caller-supplied inference backends.
library;

export 'src/caption_options.dart'
    show
        CaptionOptions,
        CaptionTranslationUnavailable,
        captionAccelerator,
        captionAcceleratorName,
        captionLanguageCodes,
        captionNormalizeForTranslation,
        captionOutputLanguages,
        captionResultLanguage,
        captionSpeechProvider;
export 'src/models/caption_model_catalog.dart'
    show CaptionHubModel, CaptionModelCatalog;
export 'src/models/caption_model_store.dart' show CaptionModelStore;
export 'src/models/local_caption_model.dart'
    show CaptionModelFile, LocalCaptionModel;
export 'src/recognition/caption_recognizer.dart'
    show CaptionRecognizer, CaptionRecognizerFactory;
export 'src/session/caption_cue.dart' show CaptionCue, captionCuesFromTokens;
export 'src/session/caption_session.dart'
    show CaptionFrame, CaptionSession, CaptionStatus;
export 'src/translation/caption_translator.dart'
    show CaptionTranslator, CaptionTranslatorFactory;
export 'src/workers/caption_worker.dart' show CaptionWorker;
