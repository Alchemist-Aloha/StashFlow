# StashFlow v1.45.0

## 📺 Android TV (Experimental)

Android TV support is experimental in this release. Expect rough edges, and please report anything that is hard or impossible to reach with the remote.

- StashFlow now appears in the Android TV launcher with its own banner. The same Android APK installs on phones, tablets, and TVs.
- Everything can be navigated with just the D-pad, Confirm, and Back. Long presses add shortcuts: hold Left to jump to the navigation rail, hold Confirm on a card to open its details, and hold and release Back to open a Quick Menu with page actions such as Sort and Filter.
- The layout uses a compact navigation rail that expands when focused and shows a Now Playing entry, stays in landscape, and adds overscan margins. Top app bars stay docked, so focused items are never hidden behind them.
- Focused cards are highlighted with a high-contrast border.
- Scene details: the inline video gets focus first, Confirm goes fullscreen, and the actions, performers, details text, and related content are all reachable with the remote.
- Fullscreen video: with the controls hidden, Left/Right seek 10 seconds, holding Left/Right scrubs with a thumbnail preview, and holding Confirm plays at 2×. Confirm shows the controls, where the D-pad moves between buttons and the progress bar. Back hides the controls first, then exits fullscreen. After the controls auto-hide, they reopen on the control you last used.
- Fullscreen images: Left/Right page through images, holding Left/Right jumps 5 images, and the header and footer controls can be reached with the remote.
- Settings sliders change with Left/Right, while Up/Down move to the next setting.

## 🔔 Android Background Playback

- Fixed queue playback stopping when the screen is locked. The next scene no longer stays paused at 0:00 after an automatic advance, and scenes you open afterwards no longer pause at their start until you press Play.
- After a phone call or another app takes over audio, starting a scene now plays it again instead of leaving it paused.

## 🌐 Web

- The web version now runs as WebAssembly in browsers that support it, with the previous JavaScript build kept as a fallback for older browsers.
- Fixed the seek bar jumping back to the resume point after dragging it to an earlier position in a resumed scene. The video now plays from where you drop the thumb, and the bar shows the right time.

## 🔎 Library Lists

- Loading a saved filter now clears the "Searching for: …" banner when the filter removes the search, so the banner no longer stays over unfiltered results.

## 🍎 macOS

- Fixed login on macOS. Server credentials are now saved and read back correctly from the keychain, with a working fallback when the keychain is unavailable.
