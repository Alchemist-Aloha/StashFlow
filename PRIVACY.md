# StashFlow Privacy Policy

_Last updated: 2026-12-18_

StashFlow is an open-source client for a Stash server that you run or choose.
The developer operates no server for StashFlow and collects no data: the app
has no analytics, telemetry, advertising or crash reporting.

## Data stored on your device

StashFlow stores the following only on your device, in app storage and the
platform's secure storage where available:

- Server profiles: server addresses, API keys, usernames and passwords, cookie
  headers and certificate choices.
- App settings, search history, and caches of images, media and GraphQL
  responses.
- Local caption models you choose to download, and API settings you enter for
  caption transcription or translation.

This data is not sent to the developer. To delete it, clear it in the app's
settings, clear the app's data, or uninstall the app.

## Data sent over the network

StashFlow connects only to these destinations:

- **Your Stash server.** Library requests, media playback and your server
  credentials go only to the server address you configure.
- **GitHub** (`api.github.com`, `github.com`), when the app checks for or
  downloads updates, or downloads a caption model hosted there. GitHub receives your IP address and standard request
  headers. See the [GitHub Privacy Statement](https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement).
- **Hugging Face** (`huggingface.co`), only when you browse or download local
  caption models or open a model's page. The voice activity model used with
  local captions is downloaded from GitHub. See the [Hugging Face Privacy Policy](https://huggingface.co/privacy).
- **An OpenAI-compatible API you configure**, only if you enable it for
  captions. Audio from the video you are playing, or caption text, is sent to
  the endpoint you entered, with your API key. That provider's privacy policy
  applies, for example the [OpenAI Privacy Policy](https://openai.com/policies/privacy-policy).

## Changes and contact

Changes to this policy are recorded in this file's history. For questions, open
an issue at <https://github.com/Alchemist-Aloha/StashFlow/issues>.
