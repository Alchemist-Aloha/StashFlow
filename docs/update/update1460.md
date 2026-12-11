# StashFlow v1.46.0

## 🔑 If You Can't Sign In After Updating

You shouldn't need to sign in again or reset anything after this update. If a server stops connecting, try these steps in order:

1. Open the server profile, check its authentication mode and credentials, and tap **Save**. For password profiles, saving signs in again and replaces the stored session. This also fixes profiles whose authentication mode was changed while another server was active.
2. Tap **Test Connection** in the profile editor to tell a wrong password or API key apart from a network or URL problem.
3. As a last resort, delete the profile and add it again. A new profile starts with fresh credentials and session storage.

## 🔐 Server Connection

- Password profiles reuse valid sessions at startup. If Stash rejects a session, StashFlow signs in again and retries the request once. Native playback can also reopen a rejected stream at the current position after renewing the session.
- Password login handles same-host redirects from HTTP to HTTPS, and signing out cancels pending sign-ins so they can't restore the session.
- Switching servers uses the saved authentication mode, even if you changed it while that profile was inactive. The first request now waits for a stored API key, Basic credentials, or bearer token to load.
- Password sessions renew less often, so thumbnails no longer redraw every time Stash sends a fresh session cookie.
- Library and connection errors use clearer, localized messages. A stalled library request times out after 15 seconds, and the video player's **Stream Source** menu offers **Retry** when it can't load sources.

## 🧭 Navigation and Accessibility

- When more than five tabs are enabled, the compact bottom bar keeps the first four visible and puts the rest under **More**.
- Keyboard and D-pad focus skips hidden player controls, auto-hidden list headers, and collapsed scene tags. Outside Android TV, any key pressed on the focused player reveals its controls, and they stay visible while a control has keyboard focus.
- Touch controls keep larger tap areas at smaller UI scales. The mini-player title stops scrolling when system animations are disabled, and scene previews in the Tagger can be started with the keyboard.

## 🖼️ Fullscreen Images

- The image viewer now uses the fullscreen video player's layout: Back, title, rating, and O-count at the top; position, slideshow, and other viewer controls at the bottom.
- Drag the new progress slider to jump to another loaded image without paging through each one.
- Native apps keep neighboring images decoded when they fit within the viewer's memory budget, so paging back to those images doesn't require another decode.

## ▶️ Playback

- Deleting the playing scene advances to the next scene in the queue, or stops if there's no playable successor. Previous and next still work after the list reloads. Deleting a different scene doesn't interrupt playback, and deleted cards disappear without reshuffling a random sort.
- If you seek while paused, leaving the scene now saves the new resume position, including a seek back to the start. A slower save can no longer overwrite a newer checkpoint or lose recorded play time.
- The inline player keeps its full available width when its height is capped in landscape, so tall videos no longer squeeze the controls.
- On Linux, Picture-in-Picture keeps playing if a Wayland compositor enforces its own window size. Drag an edge or corner to resize the frameless window.

## 💬 Local Captions

- Speech detection and streaming recognition carry across consecutive audio chunks, so a phrase can span a chunk boundary. Streaming recognition also skips near-silent chunks.
- Whisper has more room to transcribe Chinese, Japanese, and Korean without cutting off text. SenseVoice formats recognized text more naturally, and all-caps phrases are normalized before translation.
- Local captions now default to four processing threads, an eight-second audio window, and a more sensitive speech-detection threshold. Saved settings are kept.

## 🗂️ Library and Scene Editing

- Manual scene edits keep the scene's organized status. Clearing a title, description, studio, or the last URL now saves the removal instead of bringing back the old value.
- Long scene and gallery card titles keep both the beginning and the end visible, so filename suffixes are easier to distinguish.
- The expanded Saved Presets, Sort, and Filter panels now use the same height, with actions kept in view as the contents scroll.

## 📦 Updates and Builds

- On Android, the update card in **Settings → Support** now opens **Download & Install** when the release includes a compatible APK. Otherwise it still opens the release page.
- Built with Flutter 3.50.1 to keep Linux secondary windows, including Picture-in-Picture, rendering correctly. The release also updates the JPEG XL and offline translation packages.
