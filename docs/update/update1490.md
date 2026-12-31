# StashFlow v1.49.0

## 🎬 Details Pages

- Scene Details has a new **More From This Folder** row, showing other scenes from the same folder. Scenes in subfolders are not included. **View all** opens the whole folder as a page you can sort and filter.
- Put the horizontal rows in the order you like on the scene, performer, studio, tag, and gallery pages. Go to **Interface** settings, open **Arrange Details Pages**, and drag the rows. Your order is included in configuration backups.
- On Scene Details, **Galleries** now comes after **More From Performers** by default.

## ⏯️ Player Controls

- **Swipe seek sensitivity** in Playback Settings sets how far a swipe or mouse drag across the video seeks, from 1× to 5×. The default, 1×, works as before. It isn't shown on Android TV.

## 🎲 Random Buttons

- Random buttons now show a message when there is nothing to open or the request fails, instead of doing nothing.

## 🛠️ Troubleshooting

- With debug logging on, a message now points you to the debug log when a request to your server fails.
- **Auto-Save Log on Server Errors** in Developer settings keeps the log lines leading up to each server error, even after you restart the app. It is off by default and needs debug logging. Choose how many lines to keep, read the newest 20 saved logs from the log viewer, or delete them all.

## 📦 Under the Hood

- The Linux video engine and several packages are updated, including security fixes in the library that handles archives.
