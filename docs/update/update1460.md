# StashFlow v1.46.0

## 🔑 If You Can't Sign In After Updating

You shouldn't need to sign in again or reset anything after this update. If a server stops connecting, try these steps in order:

1. Open the server profile, check its authentication mode and credentials, and tap **Save**. For password profiles, saving signs in again and replaces the stored session. This also fixes profiles whose authentication mode was changed while another server was active.
2. Tap **Test Connection** in the profile editor to tell a wrong password or API key apart from a network or URL problem.
3. As a last resort, delete the profile and add it again. A new profile starts with fresh credentials and session storage.

## 🔐 Server Connection

- Password profiles reuse valid sessions when StashFlow starts. If Stash rejects a session, StashFlow signs in again with the saved credentials and retries the request once. Native playback can also reopen a rejected stream at the current position after renewing the session.
- Password login now handles same-host redirects from HTTP to HTTPS, and signing out no longer lets a pending login restore the session.
- Switching to a server profile now always uses the authentication mode saved in that profile, even if you changed it while another server was active.
- The first request after launch or a profile switch now includes the saved API key or Basic credentials, instead of briefly failing before they load.
- Password sessions are refreshed about halfway through their lifetime instead of after every server request, which avoids redrawing every visible thumbnail and rewriting the saved session each second while you browse.
- Library and connection errors now show localized messages that distinguish rejected credentials, connection problems, and timeouts. Stalled server requests time out after 15 seconds instead of leaving the page waiting.

## 🖼️ Fullscreen Images

- The image viewer now uses the fullscreen video player's layout: Back, title, rating, and O-count at the top; position, slideshow, and other viewer controls at the bottom.
- Drag the new progress slider to jump to another loaded image without paging through each one.
- On native apps, the previous and next images stay decoded in memory so paging in either direction doesn't have to decode them again.

## ▶️ Playback

- Deleting the scene that's playing now advances to the next remaining scene in the queue, or stops if the next scene can't play or the queue has ended. Deleting another scene doesn't interrupt playback. The deleted scene disappears from the scene list right away, and a random sort keeps its order instead of reshuffling.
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
- Built with Flutter 3.50.2 and updated JPEG XL and offline translation packages.
