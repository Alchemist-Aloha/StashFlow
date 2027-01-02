# StashFlow v1.50.0

## 🎬 Theater Mode

- A new **Theater mode** button in the player fills the full width of the page with the video and moves tags, performers, and related scenes into the panel below. It appears on desktop, web, and tablets when the page is wide enough, and StashFlow remembers your choice.
- In theater mode, scroll down with the mouse wheel or trackpad to bring up the details, even over the video, and scroll up to get back to it. The wheel doesn't change the volume in this mode.
- On desktop and tablets, **Scene Details Layout** in Interface Settings sets which layout scenes open with: two columns or theater mode. It's the same choice as the player button, so changing one changes the other.
- Hide or move the button on the **Player controls** page in Playback Settings.

## 👆 Scene Details Gestures

- Pulling the video down to go fullscreen now shows what will happen: the video grows slightly, and a hint tells you when to let go. Drag back up to cancel.
- A quick flick down on the video also goes fullscreen once the details panel is at the bottom.
- Tap the handle on the details panel to raise it fully or lower it again.
- On Android and iOS, swiping in from the left or right edge of the screen no longer seeks the video, so it doesn't get in the way of the system Back gesture.
- The studio and year now stay in view with the scene title while you scroll the details.
- Going back to a scene while another one plays no longer gives its player the other video's shape.

## 🐢 Slow Servers

- Videos now wait up to 30 seconds for the server to answer instead of 5, so they can start when it has to wake a disk or is just slow.
- **Stream timeout** in Playback Settings sets how long to wait for video data, from 5 to 120 seconds. It applies to the next video you open and isn't shown on the web.
- **Request timeout** in Server Settings does the same for loading pages and other server requests. The default is still 15 seconds. Raise it if pages fail to load.

## 🖼️ AVIF Images

- Updated the AVIF decoder (dav1d 1.6.0) on Android, iOS, macOS, Windows, and Linux, with fixes for memory-safety bugs and stricter handling of damaged files.

## 🔒 Security

- Videos, previews, and subtitles for translation on another site no longer receive your Stash sign-in when StashFlow opens their address, and neither do videos on another site that start during casting. Public ones still play.
- The same goes for videos on your server that redirect to another site, and for subtitles on another site. Checking for redirects adds one short request before a video starts. If you trust where your server redirects, you can turn off **Check video redirects** in Server Settings.
- If your server gives media addresses with a different scheme, host, or port than the one in Server Settings, its videos may stop loading. Make the two match to fix this.
