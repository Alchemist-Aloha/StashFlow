# StashFlow v1.47.0

## 🏷️ Scene Tagger

- Compare local (`−`) and scraped (`+`) values under each field, including duration. The file path appears above the title, and **Show more** expands long descriptions from four lines.
- Previews stack on phones in portrait and sit side by side in landscape or on wide screens. On Android, tap anywhere on the video to reveal the controls and seek bar.
- **Skip** and a successful **Apply** scroll to the next visible scene and move keyboard focus with you.
- **Random unorganized** keeps one random order throughout a scan. Turn off **Hide unmatched scenes** to see scenes already checked without restarting. Page size and sorting are disabled in this mode.
- Scene Tagger remembers your mode, scraper, filters, page size, sort order, and whether you left **Configuration** open for each server profile. Search text clears when you reopen the tool.

## 🔗 Applying Scraped Metadata

- **Apply** keeps existing performers and tags and adds matches without duplicates. Unmatched tags are skipped.
- You can choose to create the unmatched performers listed for a result. This is off by default and resets when you select a different match.
- Scraped scene saves now allow up to 60 seconds. If a save fails, the scene stays in review. Retrying checks for performers already created so they aren't added twice.

## 🔌 Older Stash Servers

- Performer and scene details now open on Stash v0.30.x instead of showing an error. On that version, career dates are read from and saved to the older career length field, and scene details have no custom fields.
- Performer edits and scraping work on v0.30.x too.
- StashFlow needs **Stash v0.30.0 or later**. Use **v0.32.0 or later** for every feature. The README lists what is unavailable on older servers.

## 🎬 Video Player Gestures

- Double-tap seeking and drag seeking now work together, so the **Seek interaction** setting is gone. Double-tap the left or right side to skip 10 seconds, keep tapping to skip further, or drag sideways to scrub.
- With a mouse on desktop and web, double-click toggles fullscreen and dragging the video seeks. Touchscreens on desktop and web use the same gestures as phones.
- On Android and iOS, swiping down from the top edge of the video opens the status bar without seeking, showing controls, or changing brightness.

## 🖼️ Images on Performer, Studio, and Tag Pages

- Performer, studio, and tag pages now have an **Images** row next to their scenes and galleries, with landscape cards the same size as the scene and gallery cards. Tap an image to open it fullscreen and swipe through all of that page's images, or tap **View all** to see them in a grid.
- The first time you open **Galleries**, a short tip points to the image button that lists every image in one place: in the bottom action bar on phones, tablets, and desktop, or in the top toolbar on Android TV. If you'd rather browse images than galleries, show the **Images** tab in **Settings › Interface › Customize Tabs**.

## 🗂️ Browsing and Navigation

- Scenes and Galleries now share the same default layout: two columns on phones and three at tablet and desktop widths. Your saved column counts still take precedence.
- In landscape on Android, pages and the mini player stay clear of the navigation bar and camera cutout, so the mini player's close button is no longer hidden under the bar. Fullscreen video still fills the screen.
- Drag the **Sort** header down to close the sheet. In Scene Details, flick the panel up or down to expand or collapse it, or drag slowly to leave it partway open.

## 📦 Updates and Nightly Builds

- Opening **Settings → Support** or switching update channels runs a fresh check. Support now shows the installed build number alongside the version.
- The 24-hour limit on update notices applies to each release separately. A newer release can prompt you the same day.
- Android APKs are smaller to download because their native libraries are now compressed.
- Nightly downloads include the build number in their filenames. StashFlow recognizes a higher build even when the version stays the same and no longer offers the same build again.
