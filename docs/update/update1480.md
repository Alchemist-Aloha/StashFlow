# StashFlow v1.48.0

## 💬 Generated Captions

- On-device subtitles are now called **Generated captions**. Open **Generate captions…** in the player's subtitle menu to set them up.
- Options are grouped into **Transcription** and **Translation**. Run each one **On device**, through an **OpenAI-compatible API**, or skip it, in any combination.
- To translate subtitles a scene already has, set **Transcribe with** to **Skip – translate existing subtitles**.
- **Check server** tests your API address and key and lists the server's models to pick from. When both steps use an API, translation can have its own server and key.
- When you use an API, audio or subtitle text is sent to the server you enter. API keys are kept in secure storage and left out of configuration backups. With **On device** selected for both steps, audio and text stay on your device.
- Captions pause in Picture-in-Picture, in the background, and in the mini player, then continue from the current position when you return to the player.

## 📝 Subtitles

- Subtitles from your Stash server now load when you sign in with a username and password.
- If a subtitle can't be loaded, the one you were watching stays on, and the menu shows the right selection.
- Subtitles you choose while a video is paused show right away on macOS and iOS, and switching between two tracks with the same line no longer blanks it.
- Subtitles stay on when a feed video loops, when you seek in a converted stream, and after an expired session is renewed.
- The subtitle language you pick carries over to the next scenes, including feed scenes you open in the main player, even if they offer it in another format. Until you pick one, each scene uses your default language.
- Subtitles keep your chosen size on portrait videos in the feed, and follow rotation, resizing, and position changes right away.
- Desktop Picture-in-Picture uses your subtitle size, alignment, and position.
- In the web app, choosing **None** turns subtitles off, and three or more lines shown at the same time all appear.

## ⚡ Faster Playback and Pages

- Next and Previous are much quicker in the apps. StashFlow gets the neighbouring scenes ready in the background once the current video has buffered enough. This works for direct streams outside the feed.
- Direct streams start faster on distant servers, especially MKV files, some MP4 files, and videos resumed partway through. This doesn't apply on iOS or the web.
- With a username and password, videos no longer wait for a sign-in check each time.
- Scene, performer, studio, tag, and group pages open right away with what a list already loaded, then fill in the rest.

## ⏯️ Player Controls and Navigation

- In Scene Details, swipe down on the video to go fullscreen. If the details panel is raised, the first swipe lowers it.
- The fullscreen player has new **Rating** and **O-Count** buttons. Hide, move, or reorder them on the **Player controls** page in Playback Settings, where you can also add them to the inline player.
- Next, Previous, auto-play, and the feed now continue each scene from where you left off, and briefly opening a scene no longer resets its saved position.
- Next keeps going past the scenes already loaded in a list, and always follows the scene that is playing.
- Marker cards open the scene at the marker's time.
- Opening a scene from Scene Tagger and going back returns you to the same results.
- On Android, seeking just as a video starts no longer jumps back to the earlier position.

## 🎬 Scenes and Feed

- Rating a scene or adding to its O-count in the feed no longer sends you back to the first page. The feed and scene list keep their place after ratings, O-counts, and edits.
- StashFlow asks the server for less: watching, rating, or editing a scene no longer reloads the whole list, and random buttons need only one request.
- The macOS and iOS apps now use a much newer video engine, mpv 0.42 instead of 0.36.

## 🗂️ Tools and Pickers

- Deleting selected scenes in the deduplicator is now one all-or-nothing step: if it fails, no scenes are removed from your library. The results then reload with the remaining scenes still selected, so you can try again.
- Scene deletion now allows up to 60 seconds before timing out, which helps with large selections.
- Performer, tag, and other pickers search once you pause typing. Performers and tags you already selected load together instead of one by one.
- Clearing the image or video cache skips unnecessary scans of the cache folders.

## 🔐 Privacy and Security

- On Android, choose what the recent apps screen shows for StashFlow: **Hidden** (the default), **Blurred**, or **Normal**. Find it in **Security** settings under **Recent apps preview**.
- **Hidden** now also blanks the preview when you open recent apps straight from StashFlow, and works on Android 12 and older.
- API keys and sign-in details are attached to media requests only when the address belongs to your active Stash server. Preview thumbnails hosted anywhere else are skipped.
- Playback errors in the debug log no longer include your API key.
