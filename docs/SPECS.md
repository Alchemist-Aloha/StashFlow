# StashFlow Product and Design Specifications

Current, category-based contracts for agents working in this repository.
Implementation history belongs in Git; this file describes the product and
architecture that should remain true after a change.

## How to use this document

- Start with the relevant category below, then verify named symbols in code.
- Treat goals, invariants, ownership boundaries, and acceptance criteria as the
  specification. File paths are navigation hints and may move during refactors.
- Update an existing category when behavior changes. Add a new section only
  when no current section owns the behavior.
- Keep implementation plans, commit narratives, and one-off bug investigations
  out of this file.
- Current code wins when a path or symbol has moved, but an intentional behavior
  change must update this document in the same change.

### Category index

- [Foundation and design system](#foundation-and-design-system)
- [Navigation and interaction](#navigation-and-interaction)
- [Lists, filtering, and discovery](#lists-filtering-and-discovery)
- [Scenes, images, and galleries](#scenes-images-and-galleries)
- [Video playback and media sessions](#video-playback-and-media-sessions)
- [Settings, authentication, and local data](#settings-authentication-and-local-data)
- [Platform and build behavior](#platform-and-build-behavior)
- [Testing and verification](#testing-and-verification)

## Foundation and design system

### Application architecture

StashFlow uses feature-oriented layers under `lib/features/`:

- `domain/` owns immutable entities and filter/configuration contracts.
- `data/` owns GraphQL documents, response mapping, and repositories.
- `presentation/` owns Riverpod state, pages, and widgets.
- `lib/core/` contains only cross-feature infrastructure with multiple proven
  consumers, including server profiles, credentials and certificate policies.
  It cannot depend on features or application composition.
- `lib/app/` composes features, including configuration backup registration
  and the application lock gate. Domain code cannot depend on presentation.
- Standalone libraries (`offline_video_captions`, `webvtt_sprites`,
  `marian_native`) are published on pub.dev from their own repositories, with
  their own tests and no dependency on the application.
  `dart scripts/check_architecture.dart` checks the application's import
  boundaries, including conditional imports and exports.

Repositories validate GraphQL results consistently and expose domain objects.
Stash before v0.31 and forks such as Vexxx lack performer `career_start` and
`career_end` (only `career_length`) and scene `custom_fields`. When the server
rejects one of these with `isUnsupportedSchemaField`, the performer and scene
repositories replay the request with a `…Legacy` document and keep using it
for that profile's client. Legacy `career_length` is parsed into career start
and end the way Stash's own migration does, and performer edits write it back
as `career_length`; scene details on those servers have no custom fields.
The bundled schema matches Stash v0.32.0, the version with full support. The
minimum supported server is Stash v0.30.0: v0.31.x lacks only the scene
`production_date` filter, and v0.30.x and Vexxx also lack later filter inputs
(v0.30.x additionally lacks the library task options and the
`stash_ids_endpoint` criterion Scene Tagger uses when creating performers).
v0.29.x and earlier fail studio detail queries. The README's server
compatibility table must change whenever these limits do.
Providers own loading, pagination, refresh, and UI state. Widgets must not make
raw GraphQL calls or persist preferences directly when a provider/service owns
that concern.

Do not recreate removed generic abstractions such as `BaseRepository`,
`MediaCard`, `MediaHeader`, `DataMapper`, or `MediaStrip`. Prefer focused feature
components and existing shared primitives such as `ListPageScaffold`, filter
sheets, saved-filter UI, `StashImage`, and common state views.

### Material 3 and responsive layout

- Follow Material 3 expressive patterns with readable hierarchy, soft shapes,
  consistent interaction states, and accessible contrast.
- Use `context.dimensions.spacingSmall`, `spacingMedium`, and `spacingLarge` for
  padding, margins, and gaps.
- Use `context.dimensions.buttonHeight` for component height and multiply manual
  icon sizes by `context.dimensions.fontSizeFactor`.
- Do not introduce hardcoded layout spacing or static `AppTheme` dimension
  constants.
- Layout must react immediately to `appGlobalScaleProvider` changes without
  overflow at supported scale extremes.
- Card titles use the already scaled `context.dimensions.cardTitleFontSize` once.
  Scene and gallery cards share `MediaCardMetadata` for title, studio, optional
  avatars, and the localized More action. Metadata spacing and icons scale with
  the theme; the action keeps a minimum 48-logical-pixel touch target. Horizontal
  strips measure this same recipe, including action height, rather than keeping
  a separate set of fixed row dimensions.
- Scene and gallery card titles that overflow their two lines keep their start
  and end: earlier lines wrap naturally and the last line elides its middle, so
  file-stem suffixes stay visible.
- Scene tagger and deduplicator share `SceneToolLayout`. Its spacing, panel
  widths, and manual icon sizes follow the UI scale; the side-column breakpoint
  reserves the corresponding scaled width. Pagination labels wrap within the
  space between buttons rather than overflowing on narrow screens.
  The compact configuration panel keeps its header fixed, shows a scrollbar
  when it overflows, and hints at more settings before the user scrolls.
- Scene Tagger remembers mode, scraper, page size, sorting, filters, Hide
  unmatched scenes and configuration expansion per server profile. Reopening
  clears the search and starts on page one or an idle random scan. If the
  saved scraper is unavailable, the first available scraper is selected.
  Opening a scene stops the inline preview and keeps the tagger below it, so
  Back returns to the same results.
- Scene Tagger's Random unorganized mode uses one random order per run,
  disables page size, sort and direction, and leaves Current page preferences intact.
  Hide unmatched scenes is on by default. Turning it off reveals checked
  scenes in scan order without restarting the scan or restoring skipped or
  applied scenes.
  Review pairs local (`-`) and scraped (`+`) values under each metadata field.
  Files and Path are read-only context, shown without diff markers or tint.
  Path precedes Title. Duration compares the first local file with the selected
  scrape in clock time, omitting unavailable values.
  Phone portraits stack previews; landscape and wide cards pair them horizontally.
  Long descriptions expand from four lines. Skip and successful Apply advance
  scroll and keyboard focus to the next visible scene when available.
  Apply keeps existing performer and tag links and adds matches without
  duplicates. Unmatched tags are skipped. Creating named unmatched performers
  is opt-in for the selected result only. Switching matches clears that choice.
  Creation uses the original scraper's Stash ID when available. A failed save
  leaves the scene in review; performers already created remain in Stash and
  are looked up again on retry.
- Primary list-page app-bar titles keep the larger list title size. Performer,
  studio, tag, and gallery details omit the app-bar heading while keeping
  navigation and toolbar actions; their entity identity remains in the content.
  Other detail pages use the standard AppBar title style.
- View-all media grids for performers, studios, tags, and groups, and view-all
  gallery grids for performers, studios, and tags, use the owning entity name
  as the app-bar title. Resolve names from entity details for both nested and
  legacy direct routes; use localized Media or Galleries labels while the name
  is unavailable or blank.
- Entity view-all media and gallery grids and Gallery Details show search as
  their only app-bar action, alongside standard back navigation. Sort, filter,
  and saved-filter controls remain in the bottom action pill; these pages omit
  app-bar refresh, Tools, and Settings shortcuts while retaining pull-to-refresh.
- Use capability and available-width checks instead of assuming mobile behavior
  from a platform name.
- Translucent surfaces use the shared `FrostedSurface` recipe rather than
  hand-rolled `BackdropFilter` + `Container` pairs, and apply it only where
  content passes behind the surface. Opaque fills omit the backdrop blur layer
  while retaining their tint, clipping, border, shadow, and layout.
  `FrostedSurface` joins the nearest `BackdropGroup`; a group may only hold
  surfaces that never overlap, such as the list-page app bar and action pill.
- A surface that floats over scrolling content must publish its height as an
  inset (scroll padding, or `MediaQuery` bottom padding) so no content is
  permanently hidden behind it.
- `SideSystemBarInset` in the app builder keeps every route clear of left and
  right system insets (the landscape navigation bar and display cutouts),
  backed by the surface color. Top and bottom insets stay with each page.
  Fullscreen video is exempt and keeps the whole screen.
- Scene, performer, studio, tag, and group details use `DetailPageScrollView`
  for lazy vertical sections with native per-section repaint boundaries.
  Headers remain full-width, content padding follows the theme, and floating
  chrome insets and pull-to-refresh remain intact. Visited sections stay mounted
  for the page's lifetime so inline playback, expanded metadata, and horizontal
  strip positions survive scrolling away and back. This retention is only for
  the finite detail-section list, not unbounded media grids.
- List page and performer, studio, tag, and group details top app bars use the
  shared `FrostedAppBar`: they float over the content as frosted glass, and
  content scrolls underneath them behind a fixed top scroll inset of the bar's
  height (`FrostedAppBar.topInset`).
- With "auto-hide top app bar" on, list pages slide the bar away on downward
  user scrolls and back on upward ones. The floating bar stays frosted with the
  stronger `frostedFloatingChromeAlpha` tint, drops its backdrop blur once fully
  slid out (restoring it as it slides back), the content keeps a fixed top
  scroll inset of the full bar height, and toggling rebuilds only the bar.
  Custom bodies such as the scene feed keep a fixed bar.
- Floating list actions and pull-up panels clear the mini-player inset. The
  shell publishes its floating band in both bottom `padding` and `viewPadding`
  so default Scaffold FAB placement also clears it. Pages
  inherit the shell body's remaining safe area; system padding already consumed
  by the navigation bar must not be restored below their content or sheets.
- Interface Settings offers an off-by-default mini-player bottom spacer for
  taskbars that obscure bottom controls. Its 0–200 logical-pixel offset defaults
  to 64 and remains independent of the app UI scale. The shell moves the
  mini-player and publishes the same extra clearance through both bottom inset
  fields, preserving the gaps to action pills, random buttons, and filter/sort
  panels. The clearance also applies without active playback, but not in
  fullscreen. Disabling the spacer retains the selected offset. The layout
  providers own `mini_player_bottom_spacer_enabled` and
  `mini_player_bottom_offset`; both are included in configuration backups.

Canonical implementation:

- `lib/core/presentation/theme/app_theme.dart`
- `lib/core/presentation/providers/layout_settings_provider.dart`
- `lib/core/utils/responsive.dart`
- `lib/core/presentation/widgets/frosted_surface.dart`
- `lib/core/presentation/widgets/detail_page_scroll_view.dart`

### Theme personalization

The app supports light/dark/system theme modes, a persisted Material seed color,
and a True Black option for dark themes. Theme changes apply without restart.
Custom primary colors open a full-spectrum hue/saturation/brightness dialog with
synchronized hex input (6-digit RGB or 8-digit ARGB, optionally prefixed by `#`).
Apply persists the selected color; canceling does not change the active theme.
Invalid hex input disables Apply and displays localized guidance.
Appearance also offers System, Serif, Monospace, Manrope, Outfit, Space
Grotesk, Inter, Lora, and JetBrains Mono font families. The six named families
are bundled under the SIL Open Font License; missing glyphs use platform
fallback. The `appFontFamilyProvider` owns the `app_font_family` preference;
unknown or absent values fall back to System. Font changes apply immediately to
both themes.
True Black may replace dark surfaces with black, but text, outlines, disabled
states, and overlays must retain accessible contrast.

### Localization and accessibility

- User-visible strings must use ARB keys; never ship new plain strings.
- Maintain de, es, fr, it, ja, ko, ru, zh, zh_Hans, and zh_Hant alongside
  English.
- Preserve placeholders exactly across locales.
- Run `flutter gen-l10n` after ARB changes and validate translations with the
  scripts under `scripts/`.
- Interactive icons require a tooltip or semantic label.
- Keyboard focus order, touch targets, screen-reader labels, and disabled-state
  meaning must remain clear at every supported scale.
- Touch platforms keep 48 dp hit areas when the UI scale shrinks a control's
  visible size: compact buttons inherit the theme's platform tap-target size
  instead of forcing `shrinkWrap`.
- Content that is slid out, clipped, faded out, or otherwise hidden leaves
  keyboard and D-pad traversal (for example the auto-hidden list app bar,
  collapsed tag chips below the visible rows, hidden player controls, and
  faded desktop PiP buttons). Off Android TV, any key on the player reveals its
  hidden controls, and auto-hide waits while a control holds keyboard focus.
- Looping decorative motion, such as the mini-player title marquee, stops and
  renders statically when the system disables animations.

## Navigation and interaction

### Application shell and routes

`ShellPage` and the GoRouter configuration own top-level navigation. The shell
must preserve feature state while switching branches and keep the global player
outside individual route lifecycles.

The customizable navigation model contains eight tab types:

- Scenes
- Performers
- Studios
- Tags
- Galleries
- Groups
- Images
- Markers

Groups, Images, and Markers are hidden by default, including when absent from
an older saved configuration. Users may reorder tabs and change
visibility, but at least one usable destination must remain. The compact
bottom bar shows at most five destinations: with more than five visible tabs,
the first four stay direct and the rest open from a trailing More sheet, which
stays selected while one of its tabs is active. UI indices must map
explicitly to the router's fixed branch indices. Selecting a destination first
unwinds trailing pages pushed from other features on the outgoing branch (for
example, a gallery and image viewer opened from performer details). Returning
to that branch restores its own details page and scroll state, not the borrowed
pages. Re-selecting the active destination after unwinding stops at its own top
page; re-selecting again resets it to the primary list and scrolls to the top.

Pages opened above the shell, such as a scene from Tools, stay above it:
`AppRouter` sends their pushes to the matching top-level route, because a second
copy of the shell cannot share its keys. Every details page a tab can open
therefore needs a top-level route with the same children.
Unwinding uses normal guarded pops, completes pushed-route futures, and lets
nested navigators reconcile between pops. A vetoed pop or superseding navigation
cancels the tab change; rapid repeated selections must not race the unwind.
Route ownership follows the configured branch routes, not URL prefixes.
Galleries opened outside the Galleries branch use that source branch's own
borrowed scoped route (`/galleries/from/<tab>/:id`, via `galleryLocation`), so
its nested Navigator never duplicates one kept open in another branch.
Android page transitions must ignore predictive back while their branch is
hidden (`BranchAwarePredictiveBackPageTransitionsBuilder`): Flutter commits a
back gesture on every accepting route, so a hidden branch's top page would
otherwise be popped behind go_router and lost on return.
The router survives preference changes and is disposed with its provider.
Edit routes without a correctly typed entity payload fall back to details.
Images reuses the existing `/galleries/images` list and fullscreen child routes
in its own shell branch, retaining saved tab order and existing image links.
When Images is hidden, those routes retain Galleries as the selected visible
navigation destination when available.
Markers likewise owns a shell branch at the existing `/scenes/markers` path;
when hidden, it selects Scenes when available. Its tab visibility and order
persist through Customize Tabs, and re-selecting it scrolls the list to the top.
The Scenes action-pill Markers shortcut and Galleries action-pill All Images
shortcut appear only while their corresponding tab is hidden. Changing tab
visibility updates these shortcuts without reopening the list page.
When their tab is hidden, the top-level Markers and All Images lists show an
app-bar back button to Scenes and Galleries respectively, including direct
links without a navigation history. System back gestures and hardware back
return to the same parent lists rather than exiting the app. Enabling the tab
removes that button and restores normal top-level back behavior reactively.
Fullscreen exits and child-route pops take precedence. Embedded gallery-detail
image browsing keeps its existing navigation.

Canonical implementation:

- `lib/features/navigation/presentation/router.dart`
- `lib/features/navigation/presentation/shell_page.dart`
- `lib/features/setup/presentation/providers/navigation_tabs_provider.dart`

### Random navigation

Random navigation is available for supported entity lists and details pages.
One global preference controls whether floating random actions are visible.
Scene random navigation has a separate preference controlling whether the
active filter is respected.

Random selection must:

- exclude the current entity when another candidate exists;
- use the current repository/filter contract rather than shuffling visible
  widgets;
- handle empty and single-result sets without navigation loops;
- preserve the originating list/filter context when practical;
- avoid duplicate requests from repeated taps;
- report an empty result or a failed request to the user.

`SceneNavigation` (`lib/features/scenes/presentation/scene_navigation.dart`)
owns the scene details route: build, recognize, and open it there, not with
literal paths. `SceneRandomNavigation` opens random scenes for every surface.
An optional `t` query parameter holds the start position in seconds; malformed
values are ignored. Back on a details page without history opens Scenes.

### Desktop and web interaction

Desktop-like behavior is capability-gated through the desktop capability and
settings providers. It includes hover feedback, keyboard navigation, player
shortcuts, and pointer-appropriate controls without weakening touch behavior.

Outside the web, the mouse Back button dispatches the app's normal Back action
across routes, dialogs, and fullscreen surfaces, respecting back interception.
At the root it does nothing rather than closing the app. Other mouse buttons
are unchanged; browsers retain their native mouse-button history handling.

Global shortcuts are suppressed while the user edits text. Keybinds are
persisted, resettable, and grouped into global-navigation, video-player, and
image-viewer contexts. Conflicts are rejected within overlapping contexts while
safe reuse across non-overlapping media contexts is allowed.

The keybinding UI must support capture cancellation, invalid-key feedback,
conflict explanation, unbinding, reset confirmation, and keyboard focus
traversal.

### Android TV navigation and layout

Android TV mode is detected at startup from Android's `UI_MODE_TYPE_TELEVISION`
or `FEATURE_LEANBACK` and exposed through `androidTvModeProvider` and
`AndroidTvScope`. On mobile phones, tablets, desktop, and web, this provider
remains `false` and existing behavior is completely unchanged.

When Android TV mode is active:

- The layout builds on the Android tablet shell (`NavigationRail` + two-column
  `SceneDetailsPage`), adding `24dp` horizontal and `16dp` vertical overscan
  margins outside fullscreen media and keeping landscape orientation rather
  than forcing portrait.
- The left `TvNavigationRail` stays compact while browsing content, expands
  with full labels when focused, and hosts a Now Playing entry when a scene is
  active instead of floating `MiniPlayer` over lists.
- `ListPageScaffold` pins its top app bar (auto-hide disabled), promotes the
  bottom action-pill controls, Random button, and Refresh into the top toolbar,
  and hides the floating bottom pill and FAB.
- Media cards render high-contrast focus borders with subtle scaling and hide
  the internal `⋮` action from D-pad traversal so one directional press moves
  one card; long-pressing Confirm opens the card's details sheet.
- All screens are navigable using only the 6 core TV remote buttons (D-pad
  Up/Down/Left/Right, Confirm, Back) plus long-press actions:
  - Library lists and entity details: top app bars dock above the scrollable
    viewport (rather than overlaying content) so D-pad focus scrolling never
    obscures top items; Long-Press Confirm opens card details; Long-Press Left
    jumps focus to the navigation rail; holding and releasing Back opens the
    contextual TV Quick Menu, including Sort and Filter where available. Root
    Back moves focus to the rail before double-Back exit.
  - Settings sliders: Left/Right adjusts the value; Up/Down moves focus to
    neighboring controls without changing the value.
  - Scene details: inline video focuses first (Confirm enters fullscreen;
    Long-Press Confirm toggles inline play/pause); Long-Press Back opens Scene
    Quick Actions; all scene actions appear inline without touch drag handles.
    Down from the inline video reaches the action row; Right reaches related
    content when present; Left returns to the navigation rail. Performer rows
    and details text are D-pad reachable; Confirm on the details expands them,
    and Up/Down scroll through text taller than the viewport before focus moves
    on. Lists nested in a scrolling detail column
    must not introduce their own `Scrollable`, because directional focus only
    moves between nodes of the same scrollable while it can scroll.
  - Fullscreen video: when controls are hidden, Confirm reveals the controls
    HUD, Long-Press Confirm holds 2.0× fast-forward, Left/Right seek ±10s,
    Long-Press Left/Right scrub with accelerating VTT preview, Up/Down show the
    controls HUD, Long-Press Up opens Playlist, Long-Press Down opens Player
    Quick Settings, and Long-Press Back exits straight to the scene grid. When
    controls are visible, D-pad selects controls across the top bar, progress
    bar, and bottom transport/utility bar; Left/Right seek when the progress bar
    is selected, Confirm clicks the selected button, and Back dismisses the HUD
    before a second Back exits fullscreen. Seeking keeps the progress bar
    selected; after the HUD auto-hides, revealing it again returns focus to the
    control that was selected (Play after a Back dismissal).
  - Fullscreen images: Left/Right page images, Long-Press Left/Right jump 5
    images, Up focuses the header controls, and Down or Confirm focuses the
    footer controls. While controls are visible, D-pad moves between them,
    Confirm activates the focused control, and Back hides the controls before a
    second Back closes the viewer. With controls hidden, Long-Press Up opens
    image details and Long-Press Down toggles slideshow. Long-Press Back, or
    Long-Press Confirm with controls hidden, opens the Image Quick Menu.
    Slideshow and clip sliders use Left/Right to adjust and Up/Down to move
    focus.
  - Sort and filter sheets trap focus inside the modal. Confirm activates the
    focused control; Long-Press Confirm applies without activating it.

Canonical implementation:

- `lib/core/tv/android_tv_provider.dart`
- `lib/core/tv/tv_key_handler.dart`
- `lib/core/tv/tv_focus_widgets.dart`
- `lib/core/tv/tv_quick_menu.dart`
- `lib/features/navigation/presentation/widgets/tv_navigation_rail.dart`

Canonical desktop keybind implementation:

- `lib/core/presentation/providers/desktop_capabilities_provider.dart`
- `lib/core/presentation/providers/desktop_settings_provider.dart`
- `lib/core/presentation/providers/keybinds_provider.dart`
- `lib/features/setup/presentation/pages/settings/keybind_settings_page.dart`

## Lists, filtering, and discovery

### Shared list behavior

Primary entity pages use `ListPageScaffold` or an equivalent shared contract for
search, loading, empty/error states, pull-to-refresh, pagination, layout choice,
and scroll ownership.

List invariants:

- Initial load, explicit refresh, and pagination are distinct states.
  Masonry pages keep the same content-sized grid layout while loading, including
  when a scroll header is present, so skeleton cards fit at narrow widths and
  supported UI scales.
- Entity list and scene-detail queries read from the network; the GraphQL cache
  is updated but never served as the one-shot answer, so refresh shows current
  server data.
- Performer, studio, tag, and group details pull-to-refresh fetch the entity
  from the network before reloading their providers and media strips.
- Pagination appends without resetting the current scroll position or active
  playback context.
- Pagination also reacts to layout changes, so a page that fits without
  scrolling still loads the next one.
- Duplicate fetches are coalesced or ignored while the same page is in flight.
  Entity lists and scoped media grids share pagination state and ignore results
  and failures from superseded queries or disposed providers.
- Failed next-page requests preserve loaded items and the page number. List,
  feed, fullscreen-image, and playlist paging show a localized error snackbar
  with Retry, which requests the failed page again.
- Empty and error states provide an appropriate recovery action.
- Scene, gallery, and marker pages always use grids; there is no list layout
  mode. The main Scenes and Galleries lists default to two columns below
  600 logical pixels wide and three at tablet and desktop widths. Saved
  column counts override these defaults. Entity media pages (performer, studio,
  tag, group) share the Scenes column preference, and entity gallery pages
  share the Galleries column preference.
- First-run dialogs (`OneTimeTip`) appear at most once per install. Saving the
  first server profile arms them all; installs that predate them never see
  them. A tip added in a later release is pending on installs that already
  armed the original tips, so upgrading users see it once. Develop settings
  can re-arm them. Each screen consumes its tip
  before opening the dialog, so dismissal or a rebuild never repeats it.
  - Scenes (route current, scenes loaded and non-empty, player not
    fullscreen): from the grid, first a Grid/Feed choice with layout sketches;
    then the tip for the active layout. Grid: long press a card for details.
    Feed: long press to fast-forward, tap the title to hide controls, open the
    up chevron for more actions.
  - Scene details (scene loaded): swipe the title to change scenes,
    double-tap to seek, and drag to seek.
  - Fullscreen images (first open): vertical/horizontal swipe choice saved to
    the Interface setting.
  - Galleries (route on screen, all-images button shown because the Images
    tab is hidden): the image button opens every image in one list; it is
    named in the bottom action pill on phones, tablets, and desktop, and in
    the top toolbar on Android TV, where list actions live. The tip also notes
    the entity details image rows and that Settings › Interface › Customize
    Tabs can show the Images tab instead. While the Images tab is visible the
    tip stays pending. Its "Got it" button takes focus for remotes and
    keyboards.
  - Choice dialogs close on a choice and keep the current value when
    dismissed; each notes where the setting can be changed later.
- In grids with a column setting, Ctrl+mouse wheel adjusts that category's
  persisted Interface setting by one column per event within the existing 1–10
  range. Wheel up reduces columns (larger cards); wheel down adds columns.
  Start from the displayed responsive count when the setting is automatic.
  Consume the shortcut without scrolling or platform zoom; ordinary scrolling,
  list/feed layouts, and horizontal strips keep their existing behavior.
- Cards receive decode-size hints so image memory use tracks rendered size.
- Shared list scroll padding reserves the measured floating action-pill height
  and its separation above the inherited mini-player inset. The final item must
  scroll fully clear of both surfaces, including after scale or action-size changes.

### Sorting and filtering

Each feature owns a typed filter entity and maps it to the server's criteria in
its repository. Filter UI edits a temporary value and commits only on Apply;
canceling a sheet must not mutate the active query. Applying sort or filters
refreshes the results automatically, including scoped entity media grids, and
resets pagination without appending responses from the previous query.

Sort/filter sheets must:

- remain usable at small heights and large UI scales;
- keep primary actions reachable;
- size sort sheets to their visible content, growing and shrinking as advanced
  options expand and collapse, up to 88% of the modal route's available height
  rather than the full `MediaQuery` screen height; overflow scrolls inside the
  panel while actions and the outside dismiss area remain reachable; the header
  stays pinned above the options, so dragging it down dismisses the sheet,
  except in sheets shorter than nine button heights, where it scrolls with them;
- give filter and saved preset panels that same expanded height, leaving their
  actions visible while the contents scroll;
- show the active-filter count accurately;
- support reset and persisted defaults where offered;
- preserve search, sort direction, and feature-specific criteria together;
- use shared filter widgets when their semantics match;
- present boolean criteria, including Organized, as localized Any/Yes/No
  chips, and minimum rating as Any plus one to five stars;
- display names (or media titles) for selected entity criteria, including restored
  filters; retain IDs for queries/removal and as a fallback if a name is unavailable;
- use `FilterField` for consistently start-aligned labels, scaled outer spacing,
  and label-to-control gaps across text, numeric, chip, and entity criteria;
- use full-width `FilterDropdown` controls with the same scalable decoration
  and minimum touch height; place value inputs below operators so long localized
  options and large UI scales do not squeeze or overflow adjacent controls.

The scene library and performer, studio, tag, and group scene grids share one
sort catalogue, including server keys and localized labels. Common scene sorts
are Date, Title, Rating, Duration, Random, Updated At, and Last Played At.
The gallery library and entity gallery grids likewise share one full catalogue;
common gallery sorts are Date, Title, File Path, Rating, Image Count, Random,
and Updated At. Image browsing, including embedded and scoped image pages,
shows Date, Title, File Path, Rating, Resolution, Random, and Updated At as common.
Other sort fields remain available in an expandable advanced section; a selected
advanced field stays in the first group so its selection remains visible when
collapsed. Sharing catalogues does not share query state: entity sorts and saved
defaults remain scoped to their existing providers.
Entity scene media categories (performer, studio, and tag) default to
Random when no sort is saved; group media defaults to ascending Scene Number in
Group, matching the group's own order, and resetting the sort restores it. Their horizontal previews, including the scene
detail page's More From rows, follow the corresponding expanded list's sort
field and direction, sharing its random seed so random ordering also agrees.
Previews preserve server order while excluding the current scene where relevant.
Performer, studio, tag, and group list sort sheets also separate common choices
from advanced fields, retaining all fields and surfacing a selected advanced
field in the first group.

Do not force every entity into the Scene filter shape. Performer, studio, tag,
group, image, gallery, scene, and marker criteria remain feature-specific.

### Saved presets

Scenes, performers, studios, tags, groups, images, galleries, and scene markers
may expose server-backed saved filters where the server mode supports them.

A saved preset contains the effective query state:

- search text;
- sort method and direction;
- active typed filter values;
- mode-specific values required to reproduce the result.

Loading a preset updates local state as one logical operation and refreshes the
list once. Saving, renaming, and deleting display progress and recoverable
errors. Shared behavior belongs in `GraphQLSavedFilterRepository`,
`SavedFilterDialog`, and the saved-filter config contract; feature adapters own
serialization differences.

### Image and preview loading

- `StashImage` is the common authenticated/cached image boundary. Native images
  and VTT sprite sheets share its `cached_network_image_ce` manager (7-day
  freshness, 100 entries) and Dio transport. Media requests use the active
  profile's headers, not a separate image cookie jar. Authenticated downloads
  validate the destination before sending credentials, and so do playback,
  cast and subtitle-translation requests: another origin gets no headers. The
  native player repeats a video's headers on redirects and for subtitles, so
  `preparePlaybackRequestProvider` first checks where the address leads (one
  ranged GET, or HEAD for live transcodes, within the Stream timeout) and hands
  over an external target directly, without headers. The Check video redirects
  switch in Server Settings (`media_redirect_check`, on by default, for all
  profiles, native only, included in configuration backups) turns that off; the
  address itself is always checked. `StashPlayer` downloads a
  subtitle itself when it and its video need different headers. HLS and DASH
  segments that redirect are not checked. Native downloads
  follow at most five same-origin redirects. Web rejects redirects because
  the browser does not expose the next destination before following it.
  On web, `StashImage` fetches bytes with the same authentication fallback and
  relies on the browser cache; prefetch is native-only.
- On native platforms, AVIF and JPEG XL bytes that the engine codec rejects
  are sniffed from the same cache entry and transcoded off the UI isolate
  (`avif_native_fork` libavif/dav1d, `jxl_native` libjxl) into an engine-decodable
  BMP, so resizing and the image cache behave as for any other format.
  Animated files show their first frame. Flutter's web engine rejects AVIF and
  JPEG XL before the browser sees them, so web routes the same sniffed bytes
  through the browser's `createImageBitmap` into that BMP path.
  `avif_native_fork` is published from `Alchemist-Aloha/avif_native`, which adds
  Windows ARM64 to upstream `avif_native`; `jxl_native`
  (`Alchemist-Aloha/jxl_native`) bundles prebuilt libjxl the same way. Targets
  without a prebuilt library build without that format and show the error state.
- List and strip callers provide appropriate `memCacheWidth`/height hints.
- Performer cards and details pass a bundled placeholder (`performerPlaceholderAsset`):
  Stash's own default silhouettes under `asset/performer_placeholders/`, rendered
  with `flutter_svg` and tinted to the theme. It replaces the broken-image icon
  on missing or failed images and on Stash's `default=true` URL, whose SVG
  response the raster decoder cannot read. Performers rotate through the set by
  numeric id (male set for `MALE`), so each keeps the same silhouette.
- Prefetch only the visible region plus a small forward buffer.
- Deduplicate concurrent requests for the same URL and decode size.
- Scene VTT sprites load only after a hover/scrub-capable interaction begins.
  Credentials (API key query parameter, Basic user info, media auth headers)
  are only attached to URLs on the active server origin (`isServerOrigin` in
  `url_resolver.dart`); VTT tracks and sprites elsewhere are skipped and
  logged. Keep at most 64 recently used tracks, expire cached 404 responses
  after one minute so newly generated previews can appear, and share concurrent
  loads independently of cache eviction.
  `webvtt_sprites` rejects malformed cues and non-finite coordinates and
  requires positive, finite dimensions. Timing cannot cross a cue boundary.
- A scene card without a usable VTT must not intercept horizontal pan gestures.
- Randomized strip ordering must remain stable across unrelated rebuilds.

## Scenes, images, and galleries

### Scene cards

Scene cards support grid and masonry layouts, localized metadata, thumbnail
badges, context actions, and optional performer avatars. Scene, gallery, and image
cards share `ThumbnailBadge`: rounded translucent corner badges with the rating
(yellow star) top-right for scenes and galleries, bottom-right for images;
scenes show the O-count bottom-left and the length (or scrub position)
bottom-right, galleries the image count bottom-right. Badge padding, corner
insets, and icons follow the UI scale alongside text. Rating and count badges
are omitted when empty. The avatar count is
controlled by `maxPerformerAvatarsProvider`; avatar size follows dynamic UI
scaling. Loading placeholders do not participate in Hero transitions.

Grid, masonry, and horizontal-strip scene cards show a thin, accessible
playback-position bar directly below the thumbnail when the saved `resumeTime`
and primary file duration are finite and positive. The ratio is clamped to
0–100%; a saved position at or beyond the duration displays a full bar. Play
count alone does not imply completion. Unplayed scenes, unknown durations, and
loading skeletons show no bar. Interface Settings exposes the default-on toggle
owned by `showScenePlaybackProgressProvider` in `layout_settings_provider.dart`;
its persisted `show_scene_playback_progress` key is included in configuration
backups, with missing keys falling back to enabled.

Cards prefer the last locally observed playback position over stale list data.
`scenePlaybackPositionProvider` receives global local-player and cast position
updates, including seeks and pauses, so returning to any scene list while a
mini-player or PiP session continues updates the matching bar in real time.
Forward progress is published in whole-second steps; backward seeks, restarts
at zero, and the first observed position apply immediately. Every provider
change schedules a frame, so sub-second ticks would redraw the app for an
invisible change. Only the bar rebuilds on position ticks; browsing cards
must not initialize a player or fetch scene details. Observed positions survive card unmounts and
playback changes/stops for the current app session, and reset when the active
server profile changes. Server resume data remains the fallback for scenes not
played in this session; this display cache does not change activity-save timing.

Square-video scene thumbnails retain their native 1:1 frame in grid and list
layouts on all platforms. If the decoded cover image is also square, stretch
its painting vertically to 1:2 and crop the top and bottom to fill that frame;
image loading must not change the card's layout bounds. Non-square covers keep
their normal fit. Other uniform-grid thumbnails use 16:9; list and masonry
thumbnails follow the source proportions, clamped to the supported card range.
Horizontal scene strips always use fixed 16:9 thumbnail frames, including for
portrait and square media. Covers fill and crop inside the thumbnail bounds;
image painting must not overlap the title and metadata below.

Hover scrubbing is enabled only for pointer-capable environments and only when
sprite data is available. Touch scrolling and card activation must remain
reliable when scrubbing is unavailable.

### Scene details

Scene details combine identity, playback, metadata, related media, and editing
without duplicating repository state. Scene, gallery, and image details sheets pin
their heading, item title, and close button (`DetailsSheetHeader`) above the
scrolling content. In the scene information panel opened from
card long-press or details, release date, rating, O-count, play count, and
organized/interactive status belong in Details; file duration and size belong
in Technical. These values do not appear in a separate summary chip row.

Saving manual scene edits preserves organized status. Clearing the title,
description, studio, or last URL persists the removal instead of retaining
the previous value. Applying a scraper result still marks the scene organized.

Layout contract:

- Breakpoints use the page body width beside any navigation rail, so portrait
  tablets get the single column.
- Below 768 logical pixels, content uses a mobile vertical composition.
- At 768 logical pixels and above, the page splits into a playback and identity
  column and a related-content column; identity, actions, and supporting metadata
  use the responsive large-screen composition.
- The inline video stays fixed at the top of the playback column. Everything
  after it lives in a scene panel that rests flush under the video, which is
  also its lowest position, and rises over the video to 88% of the page height;
  tall videos shrink, placeholders included, so the video and its controls end
  above the panel's handle strip. The panel spans the full width in one column
  and only the left column in two columns,
  where the related-content column keeps its own scrolling. Vertical swipes on
  the inline video or the panel handle move the panel. Pulling the inline video
  down at least 64 logical pixels while the panel is already at its lowest
  position, or flicking it down, enters fullscreen on release, starting the
  scene if needed; a drag that first lowers the panel never does. While pulled,
  the video grows slightly and a hint changes from pull to release, with a light
  haptic, once letting go would enter fullscreen; dragging back cancels. Tapping
  the handle raises the panel fully or lowers it again. Dragging the content
  scrolls it first; only a drag that continues past either end of the content
  moves the panel, and scroll flings never do. Releasing any drag that moved
  the panel faster than 700 logical pixels per second springs it to its highest
  or lowest position in the release direction; a slower release leaves it where
  the finger lifted. The normal content and the scene
  information panel share the handle. The scene title (at most two lines)
  with the studio and year line, and
  the information panel's header stay pinned above their scrolling content,
  and vertical swipes on them move the panel like the handle.
- Theater mode replaces the two columns on wide pages, except on Android TV, with
  the single-column composition: the inline video spans the full width and the
  scene panel holds all content, related sections included. There the wheel and
  trackpad treat the panel as part of the page, over the video too: scrolling
  down raises the panel before its content scrolls, and scrolling up past the
  content's start lowers it, so the plain wheel does not change volume. Touch and
  mouse drags behave as in the other layouts. The player's theater
  button toggles the mode (`video_theater_mode`, off by default, remembered and
  included in configuration backups); it is hidden on narrower pages, which
  ignore the mode. The Scene Details Layout choice in Interface Settings (two
  columns or theater mode) edits the same value. It is shown on desktop
  platforms and on screens at least 600 logical pixels on their shortest side,
  never on phones or Android TV.
- Details replaces the scene panel's content with the scene information panel in
  place, keeping the panel position. Its close button or system Back restores the
  panel content before Back can leave the page. Card long-press still opens scene
  information as a modal sheet.
- Header actions remain reachable without crowding the title or studio.
- Rating, add-O, details, download (where supported), and More share one action
  row directly on the page background, without a surrounding panel backdrop.
  When the controls fit, the row centers them with equal gaps between buttons.
  The O-count button uses an unfilled icon-and-count treatment.
  At narrow widths or large UI scales, the row scrolls horizontally instead
  of wrapping or shrinking touch targets. Desktop-capable layouts at non-mobile
  widths (600 logical pixels and above) show add marker, edit, refresh, and delete
  directly in the row, without More. Smaller or touch-only layouts use More to
  open a bottom panel containing add marker, edit, delete, and desktop refresh;
  selecting an action closes the panel before opening its dialog or page.
- On touch, dragging the scene title previews previous/next navigation with
  title movement and a directional chevron; completing the swipe starts the
  adjacent scene in the active queue. At queue ends, the title resists the drag
  without navigating. Once per app launch, the title gives a brief directional
  hint when an adjacent scene exists; reduced-motion users do not see it.
- Show only the available studio and year close beneath the title, pinned with it
  (Android TV pins only the title), with equal gaps above and below the action row
  and a separator
  only when both exist. When enabled in Interface Settings, a labeled Metadata
  disclosure follows the byline, starting at the leading edge when neither
  field exists. The section is off whenever no visibility preference is saved,
  regardless of install age. The default-collapse setting appears only when the
  section is enabled; disabling the section preserves that setting. Expanding or
  collapsing a scene's facts above the action row does not change either preference.
  Expanding them returns scrolled content to its start, where they appear.
- Editing and scraping entry points appear only when their prerequisites are
  available.
- Loading or failure of a secondary section must not hide the primary scene.

Marker destinations, shortcuts, and image placeholders use a map-pin icon
(`Icons.place_rounded`), matching the official Stash web UI's `faMapMarkerAlt`;
creation actions use `Icons.add_location_alt_rounded`. Saved-filter bookmarks
remain distinct.

Scene marker rows jump playback to the marker's start time, preserving fractional
seconds. If the scene is not active, selecting a marker starts it at that time
instead of its saved resume position. Marker cards and related markers open the
scene at that time too. The separate delete action only opens
confirmation and must not seek playback.

The scene media section appears when a scene has a cover or a preview. Its
cover/preview toggle is always shown and starts on the cover when one exists;
a segment with nothing to show is disabled. Opening the sheet probes the
preview in the background. A failed probe or playback failure only disables
the preview segment, redrawing the media solely when the preview was on screen
(it then falls back to the cover, or an unavailable placeholder without one).
Cover images open the dedicated fullscreen cover viewer with zoom/pan and a
predictable exit gesture/action. Scene-info and tagger previews share
`PreviewVideoControlsTheme` for mobile and desktop control insets in normal
and fullscreen modes. These insets follow the global UI scale; sharing the
layout does not share or transfer player ownership.
On Android, the inline tagger preview starts with controls visible. A single
tap anywhere on the video toggles the controls and a separate seek bar.

Scene Details lists the groups a scene belongs to, after Performers, each with
the scene's number in that group (`#N`). Scene info's Details card adds studio
code, director, last played, created and updated times (local time zone and
locale), stash IDs, and custom fields when present; the Technical card lists
every file fingerprint by type.

Missing or unparseable scene dates remain absent in the domain model and UI;
saving an unrelated edit must not invent or send a scene date.

Performer rows may display age derived from the performer's birthdate and the
scene date. Full birthdates account for whether the birthday had occurred;
year-only birthdates use calendar-year subtraction. Invalid, missing, or
pre-birth dates omit the suffix without triggering extra performer requests.

Performer and Studio Details group unfilled favorite, shared rating, and edit
buttons in a single row below the performer identity chips or studio name.
Header padding and action spacing follow the scaled theme dimensions. Aliases
sit close to the performer identity with half the small theme spacing. Rating
changes use the entity repository, refresh details, and invalidate affected
lists after confirmation; cancellation or failed saves retain the confirmed
value, with localized feedback on failure. Performer Details shows the first
five links, with a Show more/Show less action in the section header when there
are more; group and studio details share this `EntityLinksSection`.

Group lists and Group Details show the group's front cover (and the back cover
beside it when set), falling back to the group icon for Stash's `default=true`
placeholder. Group Details also shows duration, aliases, its studio, tags,
links, and the containing groups and sub-groups with each link's description.
Group list margins, detail padding, chip gaps and icons follow scaled theme
dimensions. Group detail sections use `SectionPanel` headings rather than a
second local heading recipe. Studio detail section gaps likewise follow the
scaled theme dimensions.
Related entities open through the shared `RelatedEntityTile` and
`EntityLinkChips`, and repositories resolve every related image URL against
the active server.

Tag Details shows aliases and parent and child tags as link chips, then lists
up to 24 related performers, studios, groups, and markers (markers open their
scene). Related lists load through `relatedEntitiesProvider`, sort by scene
count, and render no section while loading or when empty. Studio Details shows
aliases, tag chips, de-duplicated links, and related performers and groups.
Performer Details' Details section lists set attributes (career start and
end, death date, weight, measurements, fake tits, penis length, circumcision,
tattoos, piercings, O-count, stash IDs, custom fields) above the biography,
then related groups and Appears With performers (co-performers, excluding the
performer). Details initially shows up to five attribute rows, with any
remaining lines used for the biography; Appears With initially shows five
performers, using Scene Details' performer-row avatar, typography, chevron, and
spacing. Blank relationship subtitles do not reserve a second line, keeping
single-line names centered with the avatar and chevron. Each overflowing
section has an independent top-right Show more /
Show less action using the shared section-header style. Performer details load
career start and end so editing never clears them.
Image details add studio code, photographer, O-count, organized, and the
description, then tag chips and the containing galleries (untitled galleries
use their zip or folder name). Links in sheets close the sheet before
navigating (`closesSheet`).

### Scene rating and metadata mutation

Interactive rating entry points share `RatingButton` and `RatingPicker`. A single
star opens a popup editor with five stars, fractional-rating selection, Clear,
and Apply/Cancel. Ratings use the server's 0–100 scale; cancelling leaves the
confirmed rating unchanged. Image metadata panels, including card long-press
details, are read-only and omit rating controls. Scene, image, and gallery
metadata panels support text selection and copying. They use the same width as
filter and sort sheets in the current navigation area: full width when narrow
and centered at up to 640 logical pixels when wider. Image panels show the
primary visual file's size in readable byte units, or a placeholder when
unavailable. Fullscreen image rating retains its image/gallery target selector.

Scene rating and metadata edits go through the scene repository. Successful
mutations update the loaded details, the scene's main-list entry, its playback
queue copies and the playing scene in place,
so the list and feed keep their loaded pages, order and position; membership
and sorting catch up on the next list refresh. Playback checkpoints likewise
update loaded details without refetching the scene. Failed mutations
leave the last confirmed value visible and provide localized feedback.

### Images and galleries

Images and Galleries are separate top-level features with independent filters,
sorting, pagination, and layout state. Gallery Details and entity All Images
browsers additionally own route-lifetime image query sessions: search, filters,
organized state, sorting, random seed, pagination, fullscreen selection, and
scroll position never overwrite the Images library or another browser. They
start with empty optional filters/search and path-ascending order, enforce their
gallery/entity restriction on every page (including after Reset or preset Apply),
and dispose their session when popped or when the active server changes. Layout
preferences and repositories remain shared. Only the library may save image
filter/sort defaults; scoped browsers may still use saved filter presets.

Gallery cards, gallery strips, and random-gallery actions open Gallery Details
without changing the Images library query. The hidden Images-tab fallback opens
the existing library session without clearing its filters. Scoped fullscreen
routes remain within the originating browser so Back, keyboard navigation,
slideshow, pagination, rating targets, and return focus use that browser's query.
Confirmed image ratings update all live image lists without refetching or
reshuffling them. Existing library URLs (`/galleries/images`, `/image/:id`) remain
supported; a library deep link outside the loaded page resolves that image as a
single-image view. A missing scoped image shows an explicit dismissible state,
never an unrelated first image. In scoped browsers, system Back (including
Android predictive Back) dismisses an open image-details or filter sheet before
leaving the browser, preserving its route, query, and scroll state. Cancelling
the gesture keeps the sheet open; a later Back can leave the browser normally.

Gallery Details exposes the shared single-star rating button in both its expanded
and collapsed headers, including for unrated galleries. The expanded section
fills the available content width, retaining scaled theme padding. Both headers
show the title and metadata without a cover thumbnail beside the title. The unfilled
details button sits beside the rating button, with the image count immediately
after it in the expanded header's action row, wrapping when space is limited.
The expanded section scrolls with the image grid as the first item of one
scroll view, so a tall header (chapters, performers, linked scenes) never
shrinks the grid viewport and dragging anywhere on the page scrolls it. Once
the expanded section has fully scrolled out of view, the collapsed header
floats as an elevated overlay pinned below the app bar, without taking layout
space or shifting the grid; it disappears as soon as any of the expanded
section scrolls back into view. Its expand button animates the page back to
the top. Nested and horizontal scrolling must not toggle the collapsed header.
When the gallery has chapters, the expanded header shows them as a horizontal
chip row; tapping one opens the scoped fullscreen viewer at the chapter's
1-based `image_index` in Stash path order, loading grid pages until that image
is present, independent of the grid's current sort.
Confirmed rating changes
refresh gallery details and update the gallery list without reshuffling it;
failures retain the confirmed value and show localized feedback. Gallery card
long-press and More actions open the same read-only metadata sheet as the details
page, with no rating editor in that sheet.

The fullscreen image viewer supports:

- platform-specific window modes: Android and iOS open without immersive
  system UI; desktop opens windowed and the footer button or the image
  fullscreen keybind (default F) toggles fullscreen,
  leaving fullscreen on close only when the viewer entered it; web keeps
  requesting immersive system UI on open;
- fullscreen-player chrome shared with the video player (edge scrim,
  transparent white overlay buttons, counter pills, slim progress slider): the
  header holds Back, the title, and top-right rating and O-count (icon and
  number only, styled like the rating button);
- server-confirmed O-count updates patch every live image browser without
  refetching, reordering, or reseeding; pending increments are disabled per image,
  and failed requests leave the displayed count unchanged;
- a footer with current-position and total-count pills above a progress
  slider that scrubs to an image (clamped to loaded items), then
  previous/slideshow/next leading and download (outside web), details, and
  desktop fullscreen trailing; short, wide viewports fold pills, slider, and
  buttons into one row;
- original-file warming for the next two and previous image (outside web),
  with the next and previous images kept decoded in memory until they stop
  being neighbours or the viewer closes, next first, within a shared 64 MiB
  RGBA budget (larger neighbours stay warm on disk only); clips are never
  prefetched as images;
- responsive manual transitions independent of slideshow timing, with repeated
  keyboard input advancing from the intended destination and touch swipes
  resynchronizing navigation to the displayed page;
- pinch, double-tap, and mouse-wheel zoom with panning bounded by the fitted
  image; an unzoomed image yields one-finger drags to page swipes at any
  angle, while a zoomed image locks the pager and pans until a drag passes its
  edge, which then continues into the page swipe; a pinch that starts while a
  page transition is still animating zooms the page it settles on;
- authenticated original-image loading through the shared `StashImage` cache;
- download/save actions with platform-appropriate permission handling;
- prefetch of nearby images without loading the entire result set.

ImageClips are identified by the primary `visual_files` entry's `VideoFile`
type, not by URL extensions. GIFs are an exception: the source format or a
case-insensitive `.gif` source-file suffix keeps them in the animated-image
viewer and image-saving path, even when reported as `VideoFile`. GIFs have no
video controls or play indicator. Gallery/image grids retain static thumbnails
with a play indicator for clips. The fullscreen viewer loops the authenticated original clip with
a dedicated play/pause and seek row in a viewer-owned media-kit session, separate
from the scene queue. Clips fill the same viewport as still images beneath the
viewer overlays. A compact floating play/seek bar sits above the measured viewer
navigation when shown, or at the bottom safe area when hidden. Clearance follows
navigation size, UI scale, orientation, and system insets without resizing the
video or recreating its session. Short layouts compact the bar while retaining
48dp minimum touch targets. Scrubbing commits one seek on release, keeps the
preview position until completion, and neither pages nor toggles viewer chrome.
Recoverable decoder errors do not tear down the surface or repeatedly pause it.
Only the selected clip mounts a player; paging away or closing detaches the
surface before releasing it, even during startup. Backgrounding pauses it once
and foregrounding resumes only previously playing media. Clips are excluded from still-image prefetch and are
saved as videos with their source extension (or server-reported MP4/WebM type).
Still images retain zoom/pan and their existing loading behavior.

Saving through `gal` must request only required access, use a recognizable
StashFlow album where supported, and report success/failure without exposing
credentials or internal URLs.

Entity details may show related galleries and gallery images through scoped
gallery filters. These views must not overwrite the user's top-level Gallery or
Image filter state. The entity image-filter-method preference controls the
server strategy and refreshes only the affected scoped view.

Performer, studio, and tag details show an Images section (`ImageStrip`, after
Galleries) previewing the first 24 images of that entity's scoped All Images
browser: the same entity restriction and image-filter method, in path-ascending
order. View all opens `/entity-images/<kind>/<id>`; tapping an image opens it in
that browser's fullscreen viewer (`…/image/<imageId>`), so swiping continues
through all of the entity's images. The preview stays within the browser's
first page, so a tapped image is always loaded. Its cards are landscape, with
the scene and gallery strips' card width, fixed 16:9 cover-cropped frame, small
spacing, and left inset; they carry no text, so the row is the frame plus the
strips' vertical padding. Pull-to-refresh reloads it; an empty preview
omits the section like the media and gallery sections.

Scene–gallery links are many-to-many. Scene Details shows a Galleries strip
(`GalleryStrip`, by default after More From Performers) and Gallery Details' expanded header shows a
Scenes strip (`SceneStrip`, own playback queue) for the first 24 linked items,
each hidden when there are none; tapping opens the linked details page. Each
page's pull-to-refresh also reloads its strip.
Scene Details' More From This Folder, last by default, is a `SceneStrip` of the
first 24 scenes directly inside the parent folder of the scene's primary file,
excluding the scene itself and subfolders. It loads when its place nears the
viewport and renders nothing while loading, on failure, or when empty. View all
opens the shared entity media grid at `/scenes/folder/media?path=<folder>`,
titled with the folder name; folders sort by path ascending by default.
Scene and gallery strips size their row from the grid cards' shared text styles
(`MediaCardText`: 16:9 thumbnail, two-line title, subtitle, and for scenes the
resume bar) under the active UI and text scale, give every card the same
slot width, and omit performer avatars so cards neither clip nor leave a gap.
The row adds equal small-spacing padding above and below the cards; the
horizontal scrollbar sits in the bottom padding.
On details pages, a strip sits medium spacing below its section header.
Settings › Interface › Arrange Details Pages orders the horizontal rows of Scene,
Performer, Studio, Tag, and Gallery Details (`detailStripOrderProvider`, one
backed-up `detail_strip_order_<page>` list each). Rows move only among
themselves; other sections keep their place. Unknown saved names are ignored,
rows missing from an older save go last, and Reset restores every default.
Group Details has one row, so it is not listed.
When a media or gallery preview successfully loads an empty list, omit its
entire section: heading, View all action, container, and section-only spacing.
Do not show a "No media found" placeholder there or rely on entity counts to
infer availability. Media and gallery sections hide independently; preserve
existing loading and failure states until a successful result is available.
Details-page scene and gallery strips keep the preview's server order, which
uses the same sort (including the random seed) and entity restriction as the
View all grid, and never reorder it client-side.
Pull-to-refresh on a View all grid draws a new random seed, so a random sort
reshuffles like the main lists; the matching details-page strip follows it.

## Video playback and media sessions

### Player ownership and rendering

StashFlow uses one global media-kit playback session. A scene may render that
session inline, in TikTok mode, or in the root fullscreen overlay, but multiple
widgets must never compete for ownership.

Responsibilities:

- `lib/features/playback/` owns the media engine, queue, playback settings,
  controls, offline captions, PiP, notification artwork, and shared player
  surface. Scene pages, scene cards, sprites, and inline acquisition stay in
  `features/scenes/`. Scene-specific adapters connect playback to stream
  resolution, resume persistence and navigation. Scenes presentation embeds
  playback widgets. No other feature may reach into playback internals.
- `GlobalPlayerState` lives in `global_player_state.dart`; PiP transitions and
  notification artwork are separate controllers that `PlayerState` drives
  through their public APIs.
- `video_player_provider.dart` coordinates global player state with dedicated
  audio-focus, background lifecycle and neighbour preloading controllers.
  Playback domain contracts keep scene persistence and navigation out of
  those controllers.
  Every start without an explicit position, including next, previous, auto-next
  and the feed, uses `PlayerState.savedPositionOf`: the position from this
  session, then the server's, and none when resuming is off or the position is
  too close to either end. Loading at zero is not a position and is not saved.
  Closing or leaving a paused scene saves a changed resume position, including
  a seek back to zero. Checkpoints for the same scene are written in order so
  a slow save cannot replace a newer position or drop elapsed play time.
- `SceneVideoPlayer` decides when an inline scene may acquire playback.
  Inline containers are no wider than 16:9, including placeholders and loading
  states; narrower video ratios retain their existing sizing. When the layout
  caps the inline height, the container keeps the full available width so
  controls are not squeezed, and the video is letterboxed inside it. Video and scene
  screenshots use contain fit against black, so wider content fits the player
  width without cropping and has black bars above and below. Fullscreen, feed,
  and PiP sizing are unchanged.
- Inactive inline players show the scene screenshot through `StashImage`, with
  a readable control scrim and the normal missing/failed-image fallback.
- Inactive inline placeholders keep the Back control in the active inline
  player's top-left position, including while playback starts.
- `PlayerSurface` owns shared visual rendering, controls, transforms, subtitles,
  buffering, and casting placeholders.
  Hidden native controls ignore position ticks unless scrubbing; their time
  pills and progress bar refresh on the next tick after they show.
- Native player surface gestures depend on the pointer kind, not the
  platform, so desktop and web touchscreens behave like Android and iOS.
  Touch: tap toggles controls, double-tap on the left/right half seeks ∓10s,
  and further taps within 700 ms keep adding 10s steps from the streak's start
  position; one-finger horizontal drags seek. Mouse: click toggles controls,
  double-click toggles fullscreen, and any primary-button drag seeks. Taps are
  resolved from raw pointer events, not tap recognizers, so double-tap and drag
  seeking never compete in the gesture arena; both are always enabled.
  On Android and iOS, inline and fullscreen, touches that start in the top
  32 logical pixels are ignored so pulling down the system status bar never
  seeks, toggles controls, or changes brightness; controls drawn there still
  respond.
  On those platforms, horizontal touch drags that start within 32 logical pixels
  of a side edge of the screen, or within the system gesture inset if larger,
  never seek, so they leave the system Back swipe alone; taps and vertical
  drags there still work.
- One-finger vertical touch drags adjust brightness (left half) and volume (right
  half) only in fullscreen. Inline players never change them; Scene Details
  uses the drag to move its scene panel or, pulling down, to enter fullscreen.
- `GlobalFullscreenOverlay` owns overlay visibility and platform fullscreen
  effects while rendering the active global scene.
- `TransformableVideoSurface` owns pinch zoom and free rotation.
- Feed page changes pause every inactive cached player, even while the next
  controller is loading. Feed completion is edge-deduplicated and owns auto-next
  only while its promoted session is visible; details, fullscreen, and PiP use
  global completion instead. Returning from global playback synchronizes the
  feed to the active scene after startup is ready, without restarting its decoder
  or resuming user-paused playback. Feed visibility uses the committed top route,
  not a retained parent route or browser URL, and reacts to both system Back and
  toolbar Back after fullscreen or details-route replacement.
- Feed title taps hide the metadata, action buttons, scrubbing bar, and overlay
  gradients. The next video tap restores these overlays without playing or
  pausing; subsequent video taps retain normal play/pause behavior. Visibility
  is shared across feed pages and remains manually controlled, with no timed
  auto-hide. Subtitles and playback continue independently of overlay visibility.
- The feed's right-side buttons show the scene's O-count above its rating;
  tapping the O-count adds one O through `sceneAddO` and updates the count.
- Scene grid returns restore scroll position and keyboard focus to the
  active scene (or the saved playlist item for random returns). Restoration is
  driven by returning to the list route, waits for list data, and must not depend
  on the original details push completing: next-scene navigation can replace it.
- A feed pool lends its active controller to the global session. On pool
  unmount or eviction of the shared controller, lifetime ownership transfers to
  the global session so the surviving
  decoder is eventually disposed, not leaked or disposed during the handoff.

Browser media uses URL/browser authentication and never passes custom HTTP
headers to media-kit. This applies to global playback, feed preloads, and previews.

The UI talks directly to media-kit state. Do not restore the removed
video-player compatibility adapters or route-owned fullscreen player.
Inline and fullscreen player utility buttons share the same overlay treatment
at the top and bottom; mirrored edge gradients keep them legible over video.
The transport group has no shared backdrop or drop shadow.
Playback settings offer a horizontal slider from 1 to 10 seconds in one-second
steps for the player controls' auto-hide delay. Two seconds is the default when
no valid preference is saved; existing saved delays are preserved. The selected
delay applies to inline and fullscreen controls while video is playing; paused controls remain visible. Opening scene details starts the inline player with its controls hidden until the viewer taps the video, playback pauses, or a player error leaves it paused (such as a browser blocking autoplay); fullscreen controls start visible. The preference is
included in configuration backups.

Swipe seek sensitivity (a 1×–5× slider in whole steps; default 1×) multiplies how far a
horizontal touch drag or mouse drag on the player surface seeks. At 1× a
full-width drag covers 30% of the video, and shorter drags cover progressively
less. It is read when a drag starts, is included in configuration backups, and
is not offered on Android TV.

Playback Settings links to a Player controls page that customizes inline and
fullscreen utility buttons separately: stream source, subtitles, speed, volume
(desktop), cast, PiP, theater (inline only), fullscreen, playlist, random scene, rating, and O-count. Each button can
be hidden, reordered by drag, and placed in the bottom row or the top-right
cluster; order within each placement follows the list. Buttons unavailable in
the current context (no PiP support, no random callback, no desktop volume) are
skipped. Defaults reproduce the original layout: playlist top right in both
modes; random, rating and O-count top right and fullscreen-only; everything else
in the bottom row. Rating shows the score and opens the shared rating dialog;
O-count shows the count and adds one per tap; both sit left of playlist.
Saved layouts tolerate unknown or duplicate ids, append newly added buttons,
and are included in configuration backups; Reset restores the defaults.

Inline, fullscreen, and feed controls share a stream source menu built from
the scene's `sceneStreams` endpoints: a two-column panel with Source (direct,
MP4, WebM, HLS, DASH) and Resolution (the selected source's variants, disabled
for direct). Selections are staged; Apply or dismissing the panel commits them,
and changing source keeps the staged resolution when offered. Committing a
different stream reopens the current player at the same
position and play state, keeping the active external subtitle; it is disabled
while casting.

Stash's MP4 and WebM transcodes are live ffmpeg pipes: they cannot byte-seek,
report no full duration, and restart timestamps at zero even when opened with
`start=`. `StashPlayer` (used by the global session and feed players) opens
them with `start=<seconds>`, reopens on every seek, and reports position,
buffer, and the scene file's duration on the absolute scene timeline, offsetting
subtitles to match. HLS, DASH, and direct streams pass through unchanged. Playback settings choose
the default source kind used when playback starts (direct by default, which
skips the `sceneStreams` query). For transcoded kinds, a default resolution
(`video_default_stream_resolution`: Original by default, then 4K, 1080p, 720p,
480p, 240p; shown only when the source is not direct) picks the highest offered
endpoint not above it, preferring the original on equal height and using the
lowest offered when all are higher. An unavailable kind or failed query falls
back to the direct stream. Downloads always use the direct file. Both
preferences are included in configuration backups.

Direct streams start through a relay on the device's loopback address
(`stream_relay_io.dart`), because mpv opens a file with several requests in a
row, each on a new connection. The relay requests the start and the last 128 KB
at once, reuses connections, and keeps up to about 4 MB of the start. It only
serves requests made until 15 seconds after the server's first answer. Later
seeks, and any answer other than a normal partial response, are redirected to
the original address, so errors and session recovery behave as without it. Its
address holds an unguessable token, ends with the player's media, and must never
appear in player state, logs or cast requests. iOS, where suspended apps lose listening sockets,
and the web open the original address.

Native players wait 30 seconds for a silent server (mpv `network-timeout`)
by default instead of media_kit's 5, so one that must wake a disk or find the file can
still start. mpv reads the option only when it opens a stream, so the value also
applies to connections that stall during playback. The Stream timeout slider in
Playback Settings changes it from 5 to 120 seconds in five-second steps
(`video_network_timeout_seconds`, included in configuration backups) for players
opened afterwards. It is not offered on the web. Image clips still give up after
12 seconds, and the caption decoder always uses 30.

The optional video debug overlay groups stream, active decoder/output, and
performance diagnostics in a bounded, scrollable panel. It follows controls
visibility and samples native mpv properties once per second only while visible.
It distinguishes source/output frame rates and decoder/output dropped frames;
unsupported metrics are shown as unavailable, not zero. Startup is the time from
the request, such as pressing Next, to the first moving frame. Prewarm appears
when the scene had been opened ahead: whether that player was used, and how long
it had taken to load. The `provider first-frame` log line lists each step. The panel never displays media
URLs or authentication headers.

### On-device transcription and translation

Playback Settings provides searchable Hub catalogs, explicit cancellable downloads,
and installed-model selection/removal. Search results fill the available search
view, resizing above the mobile keyboard rather than using a fixed screen-height
fraction. Public repository discovery is paginated
and scoped to known sherpa-onnx Whisper, transducer, SenseVoice and Paraformer
export conventions, plus CTranslate2 Marian OPUS-MT language pairs; this is not
support for arbitrary Hugging Face architectures. Selecting a repository inspects
its layout and pins its revision, file sizes, SHA-256 hashes, languages and license
before download. Unsupported layouts are rejected; only complete, atomically
installed models are usable. Existing snapshots remain selectable offline, and
a repository already installed reuses that snapshot until removed. Model cards
remain with downloaded files; large models may exceed device memory. Selections,
validated manifests and inference options are backed up, never weights or text.

`offline_video_captions` owns scheduling, model management and worker routing.
The app supplies the native recognition and translation backends and decodes
the selected media track. The package must be usable without Flutter or
bundled inference binaries.

The subtitle menu offers one Transcribe action, opening a transcription dialog
with translation as an optional switch, not a separate mode selector or menu
action. Model management is available from the dialog and Playback Settings,
not as a subtitle-menu action. The dialog remains accessible without downloaded
models so users can reach model management; Apply requires installed models.
Source and output language lists support searching localized names and language
codes. Speech and translation models can be inspected and downloaded directly
inside the dialog using the shared catalog, with progress, cancellation and
error recovery. Downloads install weights but stage model selection in the
dialog until Apply; cancelling the dialog retains completed downloads, not
configuration changes. Apply is disabled while models are loading or a download
is in progress. The responsive dialog keeps speech and optional translation
controls separate from collapsed advanced tuning. Missing-model download panels
open automatically; clearly named panels distinguish speech from translation.
Expanded download sections stretch to the full form width with scalable vertical
padding, and the desktop dialog allows a wider model-management area. Their
height follows the model details and actions rather than a clipped fixed box.
Progress and cancellation remain available even if translation is collapsed.
Content, long labels, and actions adapt to narrow widths, large UI/system text,
landscape and keyboard insets. Actions stay below the scrollable form when
height permits and join its scroll area on short viewports. Model catalogs
scroll their loading/error/retry states as well as results.
The dialog stages speech-model, source/output-language, preferred downloaded
translation-model, ASR-thread (1–8, default 4, also used by translation), audio-window
(4–12 seconds, default 8), Silero VAD threshold (0.2–0.8, default 0.4), subtitle-delay (±5 seconds),
hardware-acceleration and bilingual-display settings. Cancel
changes neither preferences nor active inference; Apply commits one configuration.
The next dialog restores the last applied models and inference options, including
the translation switch and preferred model when applying transcription; these
survive app restarts. Existing saved options without the switch default to
transcription without translation.
Multilingual Whisper, including tiny, detects language per VAD phrase when Auto
is selected; English-only `.en` exports do not. SenseVoice also supports detection
for its trained languages. Short/noisy/mixed-language phrases may need a fixed
language. A fixed source language disables automatic language detection and
its dialog status; recognizer metadata cannot override the chosen language or
translation routing. Selecting Auto enables detection again when applied.
Offline recognizers use phrase-level VAD timing, not token timestamps; Whisper
raises `max_tokens_per_second` to avoid CJK truncation, and SenseVoice enables
inverse text normalization.
Translation lazily loads the downloaded Marian model matching each phrase's
source and selected output language, keeping the two most recently used models
loaded, normalizes all-uppercase Latin phrases to sentence case, and translates
each pair's phrases of a window in one batch. A missing pair stops with a
localized recovery message, never a wrong-language fallback (brief misdetected
auto-language filler cues after an active language match pass through);
same-language output passes through.

Hardware acceleration (on by default; saved options without it default on)
selects the ONNX Runtime provider linked into the bundled sherpa-onnx binaries:
Core ML on iOS and NNAPI on Android. The macOS, Windows and Linux packages are
CPU-only, so the dialog shows acceleration as unavailable there. Speech models
with int8 graphs stay on the CPU because these providers cannot run dynamically
quantized operators. If accelerated recognizer creation fails, the worker
retries once on the CPU; Silero VAD always runs on the CPU.

The shared subtitle menu is available even without server captions, including
the feed. Its "Generate captions…" action opens the configuration dialog.
Generation, with or without translation, is opt-in and session-scoped and disables
the selected server subtitle track. None or selecting a server track stops
generation. Web and casting cannot generate subtitles. Native inline,
fullscreen, feed and PiP surfaces share timed Flutter-rendered cues and existing
subtitle font, alignment and position preferences. Server and generated captions
use one shared text style and padding recipe; the configured font size is scaled
once by the UI scale, without a server-subtitle-only multiplier. Both use the
ambient system text scaler; media-kit's default viewport-relative subtitle
shrinking must be overridden so external SRT and generated captions retain the
same configured font size even in small video surfaces.
`SubtitleOverlay` draws both above the video, never inside a scaled video box,
so cover-fitted portrait and mini-player surfaces keep the size too.

mpv loads server captions with the media's headers, so they are added only after
the media has loaded, without delaying playback. If a caption cannot be loaded,
the former track stays and the menu shows that track. A track the viewer picks
applies to later scenes, including feed scenes opened in the global player,
until playback stops: the same language in another format is used when needed,
and a scene without that language shows None but keeps the choice. Until then,
every scene follows the default subtitle language. Player errors are logged
without URL credentials or queries.

A separate, silent, untimed mpv PCM decoder serves configured contiguous windows
from one continuous segment that decodes ahead of transcription (at most 30
seconds past the latest request, then paused); the worker preserves Silero VAD
and streaming recognizer state across contiguous windows (resetting on seeks,
discontinuities, or end-of-media flush) and distributes cross-boundary cues to
overlapping cached windows. Streaming recognizers skip near-silent windows via
an energy gate. A seek outside the decoded buffer, a source change, a failure or three minutes
of audio opens a new segment. It reuses the active media URL, headers and
audio-track ID; it never changes audible playback settings. PCM output must
be accepted before opening media. ASR (sherpa-onnx) and translation
(CTranslate2/Marian with SentencePiece) run on a worker isolate. No microphone,
Google ML Kit, or extra FFmpeg distribution is involved; cloud inference only
happens when the user opts into an OpenAI-compatible API.

The dialog and the Playback settings card group options by stage. A
"Transcribe with" and a "Translate with" dropdown each pick On device,
OpenAI-compatible API or Skip, and only the chosen engine's models or server
fields follow. Both stages cannot be skipped. Skipping transcription
translates one of the scene's server subtitles instead of audio: the dialog
offers that choice only when the scene has captions, lists them (preferring the
selected track), and takes the subtitle's language code as the source when it
is a known language. The authenticated Stash caption, always served as WebVTT,
is fetched once through the media client, parsed into timed text cues (markup
stripped, lines joined), and each window's cues, clipped to it, are
translated by the API or a translation-only worker, then shown like generated
captions. In Playback settings, engine choices and model selections save at
once; server fields save with their button. The API engine sends
transcription or translation to a user-supplied base URL (http or https, no URL credentials), a
transcription model (default `whisper-1`, called through
`/audio/transcriptions` with `verbose_json` segments; each HTTP 400 first drops
the `language` hint, for auto-detecting models such as OpenASR's Qwen3-ASR, then
switches to plain `json`, one cue per window, for models such as
`gpt-4o-transcribe`, and the session keeps that downgrade) and a translation model (default `gpt-4o-mini`, called
through `/chat/completions` at the default temperature, returning a JSON array
per window; requests ask thinking models to skip reasoning with
`reasoning_effort: "none"` and `chat_template_kwargs.enable_thinking: false`,
drop both for the session after an HTTP 400, and ignore inline `<think>`
blocks; a failed translation request, such as a speech-only server's 404,
reports translation unavailable). "Check server" calls `GET /models` with the entered key and
offers the returned ids in both model fields, which still accept free text.
Any pairing works: API speech with API or downloaded translation, or a
downloaded speech model with API translation. Downloaded translation after API
transcription runs on a translation-only worker and needs a fixed source
language, because API cues carry no detected language; the dialog says so and
blocks Apply under `auto`. A downloaded speech model with API translation sends
recognized cues to `/chat/completions` on the main endpoint. When both stages
use the API, an optional translation base URL and key send `/chat/completions`
to a separate server, such as llama.cpp's `llama-server`, while transcription
stays on the speech server (for example OpenASR); left empty, translation uses
the speech server and its key. Each key is sent only to its own host, and the
translation key is stored only while a separate URL is set. Settings saved
before the split, with one switch, keep both stages on the API.
The same decoder, windows, languages, delay and bilingual
options apply; local thread, acceleration and VAD settings do not. Each window
is uploaded as 16 kHz mono WAV, near-silent windows are skipped, and segments
with a high no-speech probability are dropped. The API key lives in secure
storage, is sent only as a bearer token to the configured host, never follows
redirects, and is not backed up; the endpoint settings are. Applying a
configuration with no API stage keeps the endpoint fields.
Initial generation and uncached seeks show preparation status; real-time
throughput and accuracy depend on hardware and models, not guaranteed latency.

Seeks invalidate pending results. Scene/controller, audio-track, server/auth or
model-selection or inference-option changes stop the session and clear cues; inline/fullscreen/PiP
handoffs of the same controller do not. Generation pauses while the player is
not focused: in picture-in-picture, with the app in the background (hidden or
paused, not the transient inactive state), or while the miniplayer stands in
for the player. Pausing abandons in-flight decoding or API requests, schedules
no new windows and blanks the caption; refocusing resumes look-ahead from the
current position with cached windows intact. At most 32 windows of text are kept in
session memory; each segment's temporary append-only PCM file is removed when
the segment closes. Native errors
are replaced with localized recovery messages, never authenticated URLs or
transcript logs. Model removal first stops inference and releases its resources.

The standalone Dart package [`marian_native`](https://github.com/Alchemist-Aloha/marian_native) builds
pinned CTranslate2 and SentencePiece sources using CMake and Dart code assets,
with a CPU Ruy backend, no Python runtime and no bundled weights. It takes a
local model directory; StashFlow owns discovery, downloads and language routing.
x86_64 targets compile
AVX/AVX2/AVX-512 kernels with runtime dispatch when CMake's processor agrees
with the target; Apple targets add Accelerate for float32 GEMM (int8 stays on
Ruy). CTranslate2 offers no non-CUDA GPU backend. Android retains all three
release ABIs and its existing minimum SDK. Native changes require host smoke
tests and split-ABI APK builds; sustained performance, GPU/driver behavior,
mobile PiP and non-host platforms require device/platform acceptance.

### Native video output and decoding

- `media_kit` and `media_kit_video` come from the same revision of the
  `Alchemist-Aloha/media-kit` fork. Its core build hook downloads, verifies, and
  packages native playback libraries; do not add `media_kit_libs_*` packages.
  Windows hardware rendering uses upstream mpv's Direct3D 11 render API, not
  the former fork-specific DXGI extension. Custom/system Windows libmpv builds
  must provide the D3D11 render backend (client API 2.6 or newer).

- Playback settings persist `video_mpv_vo` and `video_mpv_hwdec`; `default`
  leaves media-kit's platform defaults unchanged. `hwdec=no` selects software
  decoding without disabling GPU rendering.
- Every newly created controller reads these preferences: global playback,
  TikTok feed, scene-info previews, and the scene tagger. Existing or preloaded
  controllers retain their configuration; restarting the app updates all of them.
- Android offers `gpu`, `gpu-next` (libplacebo), and `mediacodec_embed`; the
  pinned fork handles gpu-next surface output and all three bundled Android ABIs
  contain the renderer. GPU/driver compatibility still requires device testing.
  Desktop platforms use embedded `libmpv` output. Linux additionally offers
  `libmpv-software`, an app preference mapped to `vo=libmpv` with
  `enableHardwareAcceleration=false` (software render API). It is not an mpv
  driver name. Software rendering is slower and omits GPU rendering overrides.
  `gpu-next`, `gpu`, and standalone window outputs are not compatible with the
  current Linux render-API texture integration and must not be offered there.
  Web does not expose or apply mpv preferences.
- Linux decoder choices include `vaapi`, `vaapi-copy`, `nvdec`, `nvdec-copy`,
  and `vdpau-copy`, in addition to default, software and automatic modes. VA-API
  direct interop receives the X11/Wayland display through the pinned plugin;
  NVDEC direct interop depends on NVIDIA drivers. Copy-back modes also work with
  software output. Direct VDPAU is not offered because its X11/OpenGL requirements
  do not match the plugin's cross-session EGL integration. Hardware/driver
  availability determines whether decoding succeeds or falls back to software.
  These Linux-only choices are filtered out on other platforms and on web.
- Direct Android output requires `hwdec=mediacodec` and does not support mpv
  subtitle rendering or video filters. Selecting it sets the required decoder;
  selecting another decoder restores default output. Runtime loading also guards
  against incompatible pairs and platform-specific options imported from backups.
- Rendering selectors persist `video_mpv_<option>` for `interpolation`,
  `video-sync`, `tscale`, `scale`, `dscale`, `cscale`, and `deband`. `default`
  preserves native defaults. Interpolation supplies `video-sync=display-resample`
  unless synchronization is explicitly selected or overridden. Display timing in
  desktop render-API embedding may limit interpolation; it is not guaranteed.
- The final playback-settings section stores `video_mpv_conf`: a flat runtime
  mpv.conf subset, at most 16,384 characters, with `option=value`, bare enabled
  options, full-line `#` comments and single/double-quoted values. Duplicate
  options use the last value. Custom values override rendering selectors.
  Supported playback-tuning options are listed in the editor and allowlisted in
  `PlayerSettingsStore`; profiles, includes, scripts, paths, authentication and
  app-owned output/decoder/lifecycle options are rejected, including on import.
  Native mpv may ignore unsupported option values. Clearing and saving removes
  custom overrides, not selector choices.
- All four new-player paths await runtime option application before opening
  media. Web applies none. Direct MediaCodec and software render-API output
  omit rendering overrides but keep audio/cache tuning. Existing controllers retain their settings.
- Configuration backups include output, decoder, rendering and custom settings
  with validated keys/values. Verify
  persistence, effective controller configuration, platform filtering, and paired
  selection behavior in tests; hardware compatibility requires device testing.

### Playback queues

`PlaybackQueue` retains contextual queues keyed by `PlaybackQueueIds`. The main
scene list and entity-specific strips/media views keep independent sequences and
current indices.

Queue invariants:

- Fresh query state replaces the relevant sequence; pagination appends to it.
  If the selected scene is still in the replacement sequence, keep it selected
  by ID so refreshes (including after deleting the playing scene) retain
  previous/next navigation.
- Selecting a scene activates the queue that supplied it.
- Picking a scene from a list fills its queue from that list as shown.
  Refreshing or paging a list mirrors it into its queue, so entity grids also
  grow the open playlist. When a reload returns only the first pages, unchanged,
  and the selection lies past them, the loaded tail is kept.
- Next/previous uses the active queue order, starting from the scene that is
  playing. A scene from outside the queue, such as a random one, continues from
  the queue's selection. Replaying an earlier scene reactivates the queue whose
  selection it is. Title swipes start from the scene the page shows.
- While the last loaded scene of a paged list plays, the next page loads ahead
  so Next stays available and playback continues past it. A failed page is
  retried when that scene ends or the user steps; playback stops only when the
  list has ended or that retry fails.
- Page starts go through `PlayerState.startScene`: only the newest request may
  start, and never after its page closed or changed scenes.
- Playlist selection keeps one scene-details destination above the scene list
  or feed, clearing older scene-details history. Repeated playlist selections
  must return to the list/feed with one Back action after fullscreen exits,
  while retaining the selected queue and restoring active-scene focus.
- On desktop and web, play and queue navigation sit at the bottom left below
  the progress bar, with utility controls to the right, in both inline and
  fullscreen players. Mobile keeps transport centered over the video, separate
  from the bottom seek and utility controls. When either queue direction is
  available, both navigation buttons stay visible; the unavailable direction is disabled
  so play remains anchored between them. Navigation buttons have transparent
  backgrounds while play retains the primary filled treatment.
- Queue indices stay synchronized with TikTok swipes and direct scene changes.
- A failed stream resolution/open must not leave the active scene and queue
  index disagreeing. Successful navigation commits the target scene by ID to
  the queue that supplied it, without overwriting a newly selected queue.
- A confirmed deletion removes the scene from playback queues and reloads the
  scene list without showing deleted cards or changing the random sort seed.
  Deleting the active scene plays the next surviving scene in its queue, or
  stops if there is no playable successor. Deleting a different scene does not
  interrupt playback.
- End-of-list behavior follows the user's playback-end setting and must not
  navigate repeatedly.
- Two `PlaybackPreloader`s hold at most one paused player each, for the scenes
  after and before the active one, so next, auto-next and previous take one over
  instead of opening a stream. A step keeps the outgoing player, parked where its
  scene resumes, if it is a neighbour of the new scene, played without an error
  and is not lent by the feed; any other neighbour is opened ahead.
- Opening ahead waits for the current scene's first frame and ten seconds of
  buffer, the rest of the file, or 15 seconds without a stall. The next scene
  loads before the previous one. A paused player reads at most ten seconds ahead
  until taken. Only direct files are kept or opened ahead: a transcode would run
  on the server beside the current one.
- A start takes a preload only when scene, URL, start position and player
  settings all match; otherwise it is disposed before the other stream opens.
  Preloads are also dropped when their scene is no longer a neighbour, on stop,
  casting, entering the feed (which opens its own neighbours) or background
  without background playback. A failed preload or memory pressure is not retried
  for that scene. Browsers do not preload.
- Scene details show a copy already loaded by the player, a queue or random
  navigation while the full details load, and start playback from it. That copy
  has no details text, markers or groups, so the editor must wait for the loaded
  scene. Changing servers clears the queues, because IDs repeat across servers.
- Performer, studio, tag and group pages opened from a list, a related-entity row
  or random navigation receive the loaded entry as the route's `extra` and show
  it until their details arrive. Their editors also wait for the full details.
- Saving the outgoing scene's progress must not delay the switch. The position
  is read before the switch and the request runs in the background.

Do not collapse contextual queues into one global sequence or reintroduce the
removed manual-queue design.

### Fullscreen and transforms

Fullscreen always renders `playerState.activeScene`. Entering from details must
first establish that the page scene owns the global player. Exit cleanup must
pair with every successful enter path and remain retryable after a platform
failure. Exit navigates to the active scene's details only when the current
route (including pushed pages in any tab) is not already that scene, so a scene
opened from another entity's details keeps its tab and Back history.

Mobile fullscreen applies the configured gravity/aspect orientation behavior
and restores the main-page orientation policy on exit. Desktop and web use
their platform fullscreen boundaries without applying mobile system UI calls.

Pinch/rotate behavior:

- begins from the current transform without jumping;
- clamps scale to a usable range;
- permits free rotation;
- supports an explicit reset to identity;
- does not steal taps and drags intended for playback controls.

### Picture-in-picture

PiP is available where the platform provides it: Android uses the system PiP
window, while Windows, macOS, and Linux open a separate lightweight player
window and leave the main app window in place. Both paths share the same player
state, so entering PiP never restarts playback and leaving it restores the
presentation that was active before entering.

- The PiP surface omits navigation chrome, details, and the mini player. Desktop
  builds show only a transient minimal transport overlay over the video.
- Desktop PiP supplies its own page route factory because the multi-window
  shell captures `material_ui` as a `WidgetsApp`. Entering from the fullscreen
  player waits for native fullscreen restoration and the overlay's exit before
  opening the PiP window. A failed exit or PiP entry restores the previous
  presentation; closing PiP restores it through the normal fullscreen path.
  PiP window creation waits until the current Flutter frame has ended so its
  synchronous native frames cannot re-enter the rendering pipeline.
- The desktop PiP window is frameless, always on top where supported, and
  omitted from the taskbar, dock window collection, or equivalent. Closing it
  leaves the main window geometry and decoration untouched, and stopping
  playback also closes it so no empty player is left behind.
- The desktop PiP window follows the decoder's display aspect ratio (including
  pixel-aspect correction and rotation), updating its lock and minimum size when
  metadata arrives or the active playback controller changes. Missing metadata
  must not overwrite a known ratio with the initial fallback. It can be resized
  freely down to a small minimum, so the minimum never inflates the short side
  of portrait or ultra-wide videos. The main window's minimum remains independent
  of PiP: it is enforced by the Windows runner and by the bound main native
  window on Linux and macOS.
- Android PiP is entered through the system window and can only be left by the
  user. Preparing Android PiP's video-only presentation and displaying PiP must
  not change the activity's screen orientation. Fullscreen orientation policy
  resumes only after PiP exit; failed entry restores the previous presentation.
  Foreground entry hands off after a prepared video-only frame with controls
  hidden, rather than a fixed delay, a fullscreen slide, or an immersive-mode
  resize. PiP-only presentation also skips the fullscreen return slide.
  Background entry must not wait for suspended rendering; foreground frame
  preparation has a bounded fallback if rendering stops during a lifecycle change.
  While active, its system parameters follow decoder display-ratio changes
  (including metadata arrival, rotation, and auto-play-next) without re-entering
  PiP. Entry's initial ratio must not be resent unchanged. Ratios are clamped within Android's supported 1:2.39–2.39:1 range; missing
  or invalid metadata retains the last valid ratio. Desktop PiP is an ordinary
  window: `P` toggles it, and its minimal
  controls expose previous, play/pause, next, seeking, and exit-PiP actions.
  While focused, desktop PiP honors the configured player bindings for
  play/pause (Space), seeking (Left/Right by 5 seconds, J/L by 10 seconds),
  previous/next scene (Shift+P/Shift+N), and exit (P or Escape). Seeks stay
  within the known duration, and unavailable queue directions do nothing.
  These shortcuts remain available while the transport overlay is hidden.
  On Linux, native window focus/blur events are bridged to Flutter's per-view
  focus tree after its view frame mounts, so initial activation and switching
  between PiP and the main window route keyboard input to the active window
  without requiring a click on a control.
- Desktop window placement is best-effort. In particular, Wayland compositors
  choose window positions and may ignore always-on-top requests, so the PiP
  window may open where the compositor decides and can be dragged. Hyprland
  rules for `Picture-in-Picture — StashFlow` should float and pin the window
  without imposing a monitor-derived `size`: a generic PiP size rule overrides
  the video's requested proportions. GTK aspect hints and later client resize
  requests are also compositor-dependent on Wayland. The Linux runner removes
  PiP-only GTK decoration margins so the window dimensions describe the video
  client area. On Wayland, video-ratio changes briefly request equal minimum
  and maximum dimensions, wait up to two seconds for native resize
  confirmation, then restore free resizing and the ratio lock. A compositor
  that vetoes the size (for example umbriel's `default_floating_size_px`) keeps
  its size and PiP playback continues; if PiP opening fails after its window
  appears, that window is closed rather than left empty. Because the Linux PiP
  window is frameless, thin edge and corner strips start compositor resize
  drags. Hyprland's `keep_aspect_ratio` rule preserves
  those proportions during edge dragging without a forced initial `size`.

The Windows PiP runtime smoke uses a local video of at least 30 seconds to check
inline and fullscreen handoffs, native window geometry, playback continuity,
keyboard transport, and window cleanup:

```powershell
flutter build windows --release --no-pub -t test/windows/pip_smoke.dart
python scripts/test_windows_pip.py build/windows/x64/runner/Release path/to/video.mp4
```

### Casting

Casting discovery and session control are owned by the cast service. The player
surface displays a remote-playback state while a cast session is active. Local
and remote position/state changes must synchronize without starting duplicate
sessions. Disconnect and load failures return to a coherent local state and are
logged without leaking authenticated URLs.

A seek must not change whether the remote is playing, so a seek issued while
paused re-asserts the pause even when the renderer resumes on its own. Resuming
a cast must actually resume the remote: a renderer whose transport stopped (or
that ignored `Play`) gets the current media re-pointed at the last known
position instead of another `Play`. Remote progress must keep advancing in the
app even when the underlying session stops reporting it, and the media session
follows the remote position and state while casting rather than the paused local
player.

Remote completion follows the configured playback-end behavior. Scene changes
from queue controls, keyboard or media actions, playlists, and contextual strips
switch the active cast session to the selected scene while preserving the active
queue and its previous/next navigation.

### Background playback and Android media session

Native Picture-in-Picture is available wherever supported and its button
placement follows Player Controls. On Android, `android_auto_pip` (default
disabled; explicit saved choices are kept and included in configuration backups)
arms the system's automatic PiP
exactly while a scene plays locally (not paused, not casting), from any page or
view mode: Android 12+ uses auto-enter PiP params, older versions enter from
`onUserLeaveHint`. Entering PiP shows the video-only surface; returning restores
the prior inline/fullscreen/feed presentation and the page underneath. The
retired `video_native_pip` key is still accepted by backups and ignored.

Background playback follows the persisted preference (default enabled; an
explicit saved choice is kept). Only Android, iOS, and web show the preference;
desktop builds always keep playing when minimized and ignore the stored key.
On Android, audio focus opt-out, `android_auto_pip`, and system media controls
are shown and take effect only while background playback is on; otherwise
StashFlow pauses on focus loss, never auto-enters PiP, and publishes no media
session:

- when enabled, playback may continue while the app is backgrounded and the
  media notification remains synchronized;
- explicit pause commands from system media controls, desktop PiP, and the
  mini player suppress background keepalive until an explicit Play or foreground
  resume, including while the app is inactive;
- controller initialization must not require a Flutter render frame, so
  notification queue changes and auto-next can start while frames are suspended;
- when disabled, an active global player pauses on backgrounding unless the app
  is entering an allowed picture-in-picture path;
- preview/local auxiliary players do not inherit global background ownership.

Android Playback Settings owns the independent `video_respect_audio_focus`
boolean through PlayerSettingsStore/PlayerState. Missing or invalid values default
to enabled, including existing installs; configuration backups include the key.
“Pause when other apps play media” requests audio focus before local scene/feed
playback and pauses on focus loss (including duck requests). Background keepalive,
seek restoration, and view handoffs must not undo that pause, even after foreground
resume. A temporary interruption may resume only the same previously playing
session, with no intervening manual pause/stop or session change, and only when
lifecycle/PiP policy permits. Permanent loss or a denied/failed request requires
explicit Play or starting a scene (tapped or queue auto-advance), which clears the
interruption. Focus is held across a `playScene` handoff from one scene to the
next, so locked-screen auto-advance never re-requests it; it is released on pause,
stop, casting, or disabling the setting. Denied requests and interruption events
are written to the app log.
Disabling it permits simultaneous playback but does not restart a paused video.
Casting and preloaded/auxiliary players do not acquire global session focus.
Android can still enforce interruptions regardless of this opt-out; background
focus requests are subject to OS foreground-service restrictions.

Android Playback Settings owns the `android_system_media_controls` boolean
(default enabled; included in configuration backups). Turning it off dismisses
the notification and stops publishing to the media session immediately, so the
playback foreground service and headset controls stop; Android may then stop
background playback. The latest metadata and state are held and republished
when it is turned back on.

The Android media session publishes current title, artwork, duration, position,
playing state, and supported actions. Notification seeking performs true player
seeks and keeps position/duration synchronized. Playback completion follows the
configured end behavior. The notification intentionally has no Stop action.
The playback service leaves the foreground on pause, so a paused notification can
be swiped away and ending the session removes it.
Notification titles use the same scene display title as the app: trimmed title,
then the cleaned file-path stem, then the stream-path stem, then the default
scene label. Artwork publication and duration refreshes preserve this fallback.

Artwork caching must avoid deletion races while notification metadata still
references a file.

Linux uses the pinned `audio_service_mpris` 1.0.0-beta.3 with `wakelock_plus`
1.8.2 and their compatible D-Bus 0.8 dependency. Before `AudioService.init`,
Linux startup explicitly configures the existing D-Bus name and StashFlow
identity and enables play, pause, next, previous, and general media control;
the beta's disabled-by-default capabilities must not hide transport controls.
Other platforms retain their existing audio-service initialization.

## Settings, authentication, and local data

### Settings information architecture

The Settings hub links to focused pages for server, appearance, interface,
playback, storage, security, keybinds, developer options, and support.
Appearance Settings owns the app language choice alongside theme, color, font,
and scale preferences. On first launch (no server configured and no saved
language), the same language sheet opens before the server setup prompt. Interface Settings begins with navigation preferences.

Settings pages use the shared shell and panel components in
`lib/features/setup/presentation/widgets/settings_page_shell.dart`. They share
dynamic spacing, section hierarchy, loading/error presentation, and navigation
behavior. Server Settings may keep its specialized profile-list interactions,
but must retain the same overall visual language.
The hub matches the Tools list layout: a single column of full-width action
cards inside a shared section panel, with medium spacing between actions at
every window width and UI scale. Keyboard settings remain desktop-only.

New settings require:

- a documented owner/provider;
- a stable persisted key when persistence is needed;
- migration or fallback behavior for renamed keys;
- localized label, description, and feedback;
- inclusion in configuration backup only when safe and user-facing.

### Library maintenance tools

The Tools hub links to `/tools/library-scan` and `/tools/generate-content`.
Both use the shared Material 3 settings shell, expose the official web app's
library scan/generate options, and support the whole library or selected server
folders. Folder selection supports configured library roots, remote directory
browsing, manual paths, deduplication, and removal; an empty selection cannot run.

`LibraryTasksRepository` owns configuration, directory, and job operations through
the active profile's GraphQL client. Each page loads fresh server configuration;
`ui.taskDefaults.scan`/`generate` take precedence over legacy `defaults`, with the
official task fallbacks when neither exists. Each option change patches its task
branch using `configureUI(partial:)`, preserving unrelated UI/task settings.
Saves serialize interaction, failures restore the displayed value, and launching
is disabled until saving finishes. Generation fetches current general preview
parameters immediately before submission. Refresh reloads remote task defaults.
Task settings are remote, not part of local configuration backups.

Successful submission reports the queued job ID, not completion. The shared
server queue polls without overlapping requests while mounted, displays status,
progress, estimated remaining time, subtasks and failures, and supports stopping
one or all jobs. Switching profiles resets forms/queue and closes folder pickers;
stale responses cannot launch work on the newly selected server.

### Server profiles and authentication

Users can maintain multiple server profiles and switch the active profile.
Profile metadata is stored in SharedPreferences; credentials and the app-lock
passcode are stored in secure storage.
App-lock flags are read synchronously from SharedPreferences, so lock on
launch covers the very first frame. The background timeout is decided by
elapsed wall time on resume as well as a timer, so an app the OS froze in the
background still locks.
On Android devices with enrolled biometrics, Security Settings offers
fingerprint/face unlock through `local_auth` (`BiometricAuthService`). It
requires an enabled passcode lock, is confirmed by a successful prompt before
being saved, and only adds a prompt to the lock screen: the passcode always
remains the fallback. The prompt is shown automatically once per lock, only
while the app is in the foreground. `MainActivity` must stay a
`FlutterFragmentActivity` (via `AudioServiceFragmentActivity`) with an
AppCompat `LaunchTheme` for the system prompt to work.
On Android, Security Settings chooses what the recent-apps screen shows for the
app: hidden (default), blurred or normal. The recents card is the live window
when recents opens over the app, and a stored screenshot otherwise, so
`RecentsPreviewCover` covers the native window as soon as Android announces
recents or Home, and on activity pause. In blurred mode on Android 13+ the
stored screenshot stays disabled until the blurred frame is on screen: a missed
frame gives a blank card, never a clear one. The notification shade and split
screen are not covered while in use, and the cover never stays in
picture-in-picture. User screenshots are not blocked in any mode.
Each profile can opt into accepting a self-signed HTTPS certificate for its own
host and port on native platforms. The option defaults to off, is included in
configuration backups, and cannot override browser certificate validation.

Supported authentication modes are:

- API key;
- password with session cookies;
- HTTP Basic;
- bearer token.

GraphQL, images, downloads, and video resolution must derive authentication
from the same active profile. Switching profiles flushes or invalidates
profile-bound clients, media headers, lists, details, caches, and playback URLs
so data cannot leak across servers. Asynchronous credential loading and auth
operations may update runtime state only for the profile revision that started
them; switching profiles or disposing the provider discards stale completions.
Password profiles reuse an unexpired cookie from the profile- and endpoint-scoped
native cookie jar. GraphQL and native playback wait for credentials and login
when necessary. Stash re-signs the session on every request; the app adopts a
rolling cookie into the jar and media headers only after the stored one has used
half its lifetime, without rebuilding the GraphQL client. The saved profile's
auth mode is authoritative, including edits made while the profile was
inactive. API key, bearer, and Basic GraphQL requests also wait for credential
hydration, so the first request after launch or a profile switch is
authenticated. A Stash auth rejection triggers
one shared login and one replay. Native playback checks the session before
opening a stream; `StashPlayer`, which recovers by itself, skips that check while
the server accepted the same session in the last five minutes. If mpv reports an open failure and Stash rejects the player's
cookie, it reopens once at the current position with the renewed session.
Transient login failures get a short retry; later network requests can retry
after connectivity returns. A failed credential read does not block edits or
later login attempts, and does not store Android credentials in plaintext
preferences. Native password login resolves same-host HTTP-to-HTTPS upgrades
without forwarding a credential POST.
On web the browser keeps the HttpOnly session cookie and the cookie jar stores
nothing, so a successful login records an in-memory session marker in its
place; requests use browser credentials and never send it. Web password login
therefore needs the app on the server's origin, as when Stash serves the web
build.
Login and credential edits wait for credential hydration. Concurrent login calls
share one attempt for the current credential revision; profile changes, credential
edits, and logout prevent older login results from restoring runtime auth.
Logout cancels pending login and clears the native jar before the best-effort
server request. A rejected replay clears the session rather than leaving a
cookie available to later requests. Native playback uses the cookie scoped to
the actual media URL, including its path. Saved-profile connection checks read
only the credentials used by that profile's auth mode.
GraphQL HTTP requests have a deadline covering session recovery and response
transfer: 15 seconds by default, or 5 to 120 from the Request timeout slider in
Server Settings (`graphql_request_timeout_seconds`, for all profiles, included
in configuration backups). It is read for each request. Applying scraped scene
data and deleting scenes allow at least 60 seconds for cover uploads, file removal and server processing. The deduplicator
deletes its selection in one all-or-nothing request, then reloads and keeps
scenes that still exist selected. While saving, Scene Tagger locks that scene's
selection, Skip and Apply actions. A failed save keeps the match for manual retry.
Expired requests are cancelled; a visible failure offers
Retry instead of starting another automatic attempt. Library and detail loads
show an inline error, while failed pagination and mutations use snackbars.
Connection checks show their result inline. Error text is localized, with a
short Stash validation message when safe to display; stack traces and transport
payloads are not shown in the UI.
Saving the active password profile closes the editor only after successful login.
On failure, the editor retains the entered values and shows a localized error;
the saved configuration remains available, and retries update the same profile.
Only one save or connection test can be submitted at a time.

Server URL input accepts a user-friendly base address and normalizes it at the
network boundary. Validation errors must not echo credentials.

### Cache management

`AppCacheService` and cache state providers own image, video, and GraphQL cache
measurement and clearing. Storage Settings displays sizes, clear actions, and
supported limits.

- Cache work must remain asynchronous and tolerate missing/locked files.
- Image accounting includes `cached_network_image_ce` and legacy image-cache
  directories. Clearing empties the shared manager before removing leftover
  image files; clearing and size-limit trimming must preserve its open Hive
  metadata files. Limits apply to image files, not metadata overhead. Old cache
  entries are not imported and may download again.
- Clearing one cache type must not delete unrelated user settings or active
  media required for playback.
- Linux and Windows temporary directories are shared with other programs, so
  measuring, trimming, and clearing there touch only app-owned image cache
  folders, never generic `cache` or video folder names.
- Size displays refresh after clear/limit changes.
- Media limits apply to their documented cache only; do not imply a strict
  database limit when none exists. Web skips filesystem media-limit enforcement;
  browser storage is not available through `path_provider`.
- Errors are localized for users and detailed safely in logs.

### Application configuration backup

Configuration backup exports and replaces user-facing app configuration through
the allowlist in `AppConfigSettingsRegistry`.

Backup content may include:

- allowlisted typed SharedPreferences settings;
- server profile metadata;
- optional credentials and app-lock secret only after explicit opt-in.

Backup invariants:

- Credentials are excluded by default.
- Including credentials shows a clear unencrypted-plain-text warning.
- Imports are parsed and validated before mutation and show a replacement
  preview/confirmation.
- Replacement is atomic from the user's perspective: failures attempt rollback
  and report whether rollback succeeded.
- Missing credentials in an imported replacement remove old credentials rather
  than silently retaining them.
- Unknown preference/secure-storage keys are never imported.
- Size, structure, type, profile-reference, and schema-version limits are
  enforced.
- Backup bytes, credentials, and secret-bearing errors are never logged.
- Document adapters preserve bytes and filename/MIME metadata across desktop,
  mobile, and web flows.

Encryption and cloud synchronization are outside the current backup scope.

## Platform and build behavior

Stable and nightly builds share `.github/workflows/reusable-release.yml`.
Version-tag pushes (`v*`) publish stable releases; pushes to `dev` publish
nightly builds. Pushes to `main` do not create release candidates.
Android, Linux, web, and release jobs use Ubuntu 26.04. CI uses Flutter 3.50.1
(3.50.2 renders Linux multi-view secondary windows, such as desktop PiP, black)
and resolves dependencies with
`flutter pub get`
Pub fetches the pinned media-kit fork from GitHub. Linux installs system graphics/audio runtime
libraries, but mpv and FFmpeg are bundled by the fork's native-assets hook.

The app requires Flutter 3.50.1 or newer and Dart 3.14 or newer within Dart 3.x.
`msix` is a development dependency used only for packaging. `fastforge` runs as a
globally activated tool so its `archive` 3 pin stays out of app resolution.

Desktop window control uses the `window_manager` 0.7 native API, not its legacy
MethodChannel bridge.
Startup captures the main native window before PiP can open; later fullscreen
requests must use that same window rather than the
currently focused window. Windows obtains its initially hidden HWND from the
runner through `getWindowHandle` on `stash_app_flutter/fullscreen`, then sizes,
maximizes, shows, and focuses it. Linux and macOS set the main window's minimum,
size, and maximized state before the runner shows it. Web builds exclude the FFI
handle bridge. Linux native compilation requires GTK3, X11, and XInput headers
(`libgtk-3-dev`, `libx11-dev`, and `libxi-dev` on Debian/Ubuntu).

Stable release artifact filenames retain the full `pubspec.yaml` version,
including the build number, plus platform and architecture where applicable.
Rolling nightly artifact filenames add the channel label before the full
version, for example `StashFlow-nightly-1.46.0+120-linux-x64.AppImage`.
Successful rolling publications overwrite matching assets and then remove
obsolete assets not present in the new build.
The release title/body retains commit information. Concurrent runs for the same
rolling channel cancel older runs so older builds cannot publish over newer ones.
Linux distribution packages (AppImage, deb, and pacman) ship with adjacent
`.sha256` files referencing only the package basename, so downloads can be
verified together with `sha256sum -c <filename>.sha256`.

### macOS

The minimum deployment target is macOS 13, matching the native frameworks emitted
by the pinned Flutter SDK. While the Podfile remains, Debug and Release Flutter
xcconfigs must include the matching CocoaPods xcconfig before Flutter's generated
settings; Profile inherits Release. This supplies `PODS_ROOT` to CocoaPods build
phases even when plugins resolve through Swift Package Manager.

Stable and nightly workflows build both macOS artifacts on Apple Silicon
`macos-26` runners using native host Flutter/Dart tools, cross-compiling the
Intel artifact. They explicitly select `arm64` and `x86_64` through Flutter's
Xcode build settings, and align `CMAKE_APPLE_SILICON_PROCESSOR` with the target
so CTranslate2/Ruy select matching CPU kernels. The release build generates its
own ephemeral configuration; there is no separate configuration-only build.
ZIP filenames end in
`macos-arm64` or `macos-x86_64`, and upload artifact names are distinct.
Before packaging, the app executable and every bundled Mach-O binary must
contain the target architecture; embedded universal libraries are allowed.

### iOS

- Bundle identifier is `com.github.alchemistaloha.stashflow`; minimum iOS is 15.
- Debug and Release xcconfigs optionally include the CocoaPods xcconfig before
  Flutter's generated settings, matching macOS.
- `Info.plist` declares arbitrary loads, local-network, Face ID, photo-library,
  and background-audio usage required by server access, `local_auth`, `gal`,
  and `audio_service`.
- Stable and nightly workflows build on `macos-26` with
  `flutter build ios --release --no-codesign` and publish an unsigned
  `ios-unsigned.ipa` (`Payload/Runner.app`) for sideloading tools that re-sign
  on install. There is no App Store or TestFlight signing.

### Android

- Application ID and namespace are `io.github.alchemistaloha.stashflow`.
- Minimum Android SDK is 24.
- Compile SDK is 37; target SDK follows Flutter's supported default.
- Release APK verification uses `flutter build apk --split-per-abi`.
- R8 must preserve the Kotlin coroutine/result types and members referenced by
  Dart JNI using literal JVM names, including `Continuation` in shared-preferences
  method signatures. Keep rules remain scoped to these bridge types rather than
  entire plugin packages; release artifact inspection complements host tests.
- The Android build uses Java 21, Gradle 9.9.0 (with a verified distribution
  checksum), Android Gradle Plugin 9.5.1, and Kotlin 2.4.21. Toolchain upgrades
  must remain compatible with the checked-in build configuration and CI.
- Manifest permissions must be justified by current features; do not restore
  removed broad storage or obsolete permissions. `REQUEST_INSTALL_PACKAGES`
  backs one-click updates. Optional `android.software.leanback` and
  `android.hardware.touchscreen` (`required="false"`), a `LEANBACK_LAUNCHER`
  intent filter, and `tv_banner` allow the same APK to launch on Android TV
  without restricting phones or tablets.
- One-click updates: when the latest GitHub release has an APK for the device's
  primary ABI, the startup update dialog offers Download & Install; the Support
  settings update card opens the same dialog instead of the release page. The APK
  downloads with visible progress and cancellation into the app cache
  `app_update/` folder (the only path `AppUpdateFileProvider` exposes),
  replacing earlier downloads; it must match the release asset's SHA-256
  `digest` when GitHub publishes one. The system installer then opens; if
  StashFlow lacks the "install unknown apps" permission, its settings screen
  opens and the install continues automatically on return once granted.
  Failures offer retry and the release page. Downloaded APKs are deleted once
  the installed version is current.
- Support settings show the full installed version with its build number,
  for example `StashFlow 1.46.0+119`. Opening Support checks the selected
  channel again, independently of startup notices. Changing channels also
  refreshes the update card.
- Update channel: Support settings choose Stable (default, `releases/latest`,
  semver comparison) or Nightly (the rolling `nightly` release). Release builds
  embed their commit via `--dart-define=STASHFLOW_COMMIT`. A nightly is newer
  when the build number in its asset filenames is higher than the installed
  build number (Android split-per-abi versionCodes drop their `abi * 1000`
  offset first); an equal build number is not an update. When either build
  number is unreadable, it is newer when the `Commit:` SHA in its release body
  differs from the build's commit, and builds without a commit always treat it
  as newer. During a rolling release, use the highest published build and
  offer only APKs for that build.
- Check for updates on every startup. Show the automatic dialog at most once
  per release in 24 hours, keyed by stable tag or full nightly version
  (including build number, falling back to commit for unversioned assets).
  A newer release can prompt immediately. The Developer setting "Always show
  update dialog at startup" bypasses this limit even when current.
- Audio service, PiP, and notification behavior must continue to work after
  build or lifecycle changes.

There is no current F-Droid flavor or Fastlane metadata. Adding a store-specific
flavor requires a fresh dependency/license and reproducible-build audit; it is
not an existing supported build target.

### Windows build prerequisites

Stable and nightly workflows build Windows x64 and ARM64
ZIP bundles and EXE installers in separate jobs. ARM64 uses `windows-11-arm`
and bootstraps the pinned Flutter tag with native ARM64 Dart; the x64 release
archive must not determine the target architecture on the ARM runner. Artifact
filenames end in `windows-x64` or `windows-arm64`, and upload names are distinct.
ARM64 installers allow ARM64 systems and use 64-bit installation paths. Both
bundles must contain matching-architecture executables and DLLs, including the
Flutter engine and bundled mpv. Fastforge performs the only Windows release
build while creating the EXE installer; the ZIP then reuses that same Release
bundle. Architecture validation runs after Fastforge and before ZIP packaging
and artifact uploads; there is no separate standalone Windows build.

The on-device translation DLL and its static CTranslate2/SentencePiece
dependencies use the same static MSVC runtime. Windows ARM64 uses Ruy's fallback
CPU detection because the pinned cpuinfo does not support that platform; other
targets retain CPU detection.

The translation hook builds in a short, per-run Windows temporary directory to
avoid MSBuild tracking-file path limits in nested Ruy targets. The completed DLL
is stored in the Dart hook output, not in the consuming repository.

Windows builds require the Visual Studio C++ desktop toolchain and C++ ATL
for the active MSVC toolset and target architecture (x86/x64 or ARM64).
The Windows secure-storage plugin includes `atlstr.h`; `flutter doctor` alone
does not establish that this optional component is installed. See
[`Building from Source`](wiki/Building-from-Source.md#windows-build-dependencies).

### Windows fullscreen

Windows uses the runner-owned `WindowsFullscreenController`, called through
`stash_app_flutter/fullscreen` by `DesktopFullscreen`. It saves the main HWND's
styles and `WINDOWPLACEMENT`, removes its frame/zoom state, and sizes it directly
to the current monitor's `rcMonitor` without an intermediate unmaximize or inset
resize. Exit restores the saved styles and placement. It must preserve normal
versus maximized restore state, window bounds, monitor placement, title-bar
controls, and taskbar behavior. Fullscreen frame messages bypass normal frame
handling only for the main HWND; separate PiP windows retain their own handling.

Startup initializes the native `WindowManager` observation using the bound main
window's ID before showing it. Deferring that initialization until a fullscreen
style change can recursively enter its initial occlusion scan and deadlock the
Windows message loop.

Entering and exiting fullscreen are asynchronous transactions. Flutter must not
mark exit complete before native restoration succeeds. Failures return to a
coherent, retryable state and are logged. Repeated toggles, Alt+Tab, secondary
monitors, and entry from a maximized window must remain safe.

Do not mix a second independent `window_manager` fullscreen transition into the
native Windows path. Linux and macOS use the bound `window_manager` native
window's fullscreen property and await its matching entered/exited event. The
listener is removed on success, failure, or a 10-second timeout; no native event
must leave the shared transition queue permanently blocked.

The standalone Win32 regression test in `test/windows/runner/` checks normal and
maximized restoration, repeated toggles, full-monitor client bounds, and every
attached monitor. Run it in a Windows desktop session:

```powershell
cmake -S test/windows/runner -B build/windows-fullscreen-test
cmake --build build/windows-fullscreen-test --config Debug
ctest --test-dir build/windows-fullscreen-test -C Debug --output-on-failure
```

The Flutter runtime smoke target exercises native observation startup,
image navigation, Escape, repeated entry, and normal/maximized
restoration. Its external watchdog detects native hangs that widget tests with a
mocked fullscreen channel cannot catch. Build and run it in a desktop session:

```powershell
flutter build windows --debug --no-pub -t test/windows/image_fullscreen_smoke.dart
python scripts/test_windows_image_fullscreen.py build/windows/x64/runner/Debug
```

Also manually verify Windows 11 Alt+Tab/minimize/restore, mixed-DPI monitor
changes, taskbar visibility, title-bar controls after exit, and desktop PiP.

### Linux desktop

Stable and nightly workflows build native Linux x64 and
ARM64 jobs on Ubuntu 26.04 runners. ARM64 bootstraps the pinned Flutter tag with
native Dart. Both architectures ship ZIP, deb, AppImage, and pacman packages,
with distinct artifact names and `linux-x64` or `linux-arm64` filenames. Debian
metadata uses `amd64`/`arm64`; pacman and AppImage use `x86_64`/`aarch64`.
The AppImage tool matches the native runner architecture; its wrapper overrides
Fastforge's fixed x64 environment and removes bundled graphics-driver, C++
runtime, and glibc libraries, which must come from the user's system. Validate ELF architectures for the runner,
Flutter, mpv, and bundled libraries, and verify package architecture metadata
and the AppImage runtime before publishing.

The main window hides its GTK header bar and window decorations in Hyprland and
niri sessions, detected by complete, case-insensitive tokens in the colon-separated
`XDG_CURRENT_DESKTOP` value. Window management uses compositor shortcuts there.
Only GNOME sessions (a `GNOME` token) get a GTK client-side header bar; every
other desktop, including KDE Plasma on X11 and Wayland, gets the compositor's
native title bar with its own minimize, maximize, and close buttons. Missing
session metadata keeps decorations rather than guessing the compositor.

The runner resolves its icon/resource path relative to the executable rather
than the process working directory. Installed and directly launched builds must
show the same icon and start successfully from arbitrary working directories.
Fastforge's `stash_app_flutter` launcher executable must be copied from the
installed `StashFlow` binary after CMake fixes its RPATH to `$ORIGIN/lib`, not
from the build tree. AppImage validation checks both binaries match and that the
launcher resolves libraries relative to itself rather than CI build paths.

### Web and GitHub Pages

Web builds use the correct `/StashFlow/` base href for GitHub Pages and compile
to WebAssembly (`--wasm`), with the JavaScript build as the browser fallback.
Web-only code is selected with `dart.library.js_interop` and written against
`package:web`/`dart:js_interop`, never `dart:html`, which WebAssembly lacks;
the media-kit fork's web backend follows the same rule. Stable and
nightly workflows publish the built web artifact with the permissions and branch
behavior defined in `.github/workflows/`.

Deployment verification includes asset loading without 404s, application
startup, routing/refresh behavior under the subpath, and basic authenticated UI
interaction where browser security permits it.

## Testing and verification

### Test structure

- Unit tests cover domain mapping, filter serialization, providers, services,
  queue behavior, and pure platform helpers.
- Widget tests cover page states, settings interactions, cards, filters, player
  controls, fullscreen surfaces, keyboard focus, and localization.
- Integration/host tests cover navigation and native contracts where a unit or
  widget test cannot provide confidence.
- Live-server e2e tests under `test/e2e/` (tag `e2e`) run the real GraphQL
  repositories and auth flows (API key and password session) against a Stash
  server seeded by
  [stash-test-server](https://github.com/Alchemist-Aloha/stash-test-server).
  They skip unless `STASH_URL` is set, read expected values from the server's
  `fixtures/profile.json` (`STASH_FIXTURE`), and run in
  `.github/workflows/e2e.yml`, pinned to the server's `@v2` release. The
  profile lists handcrafted entities; the server adds deterministic bulk
  entities on top, so list assertions check the `expected` totals and that
  every handcrafted entity is present rather than exact lists. The suite checks
  sorted scene pagination, organized results, tagged marker media, and the two
  seeded duplicate files in one group. It reads marker writes back before deleting them; mutations must
  restore fixture state.
- Live password tests cover recovery from rejected, expired, and rolling
  sessions, logout, authenticated playback requests, cold-start retries, HTTPS
  upgrades, and recovery after a platform credential-read failure.
- Suites are split by area (`api_key_library`, `password_session`,
  `profile_auth`) and share helpers from `test/e2e/support/stash_e2e.dart`.
- Behavior that depends on how Stash responds (schema field mapping, login and
  session cookies, saved filters, library tasks) is tested live in e2e. Unit
  tests use fakes only for client-side logic: filter construction, response
  validation, error classification, and transport timing or failures a real
  server cannot produce on demand.
- The GUI e2e test `integration_test/app_e2e_test.dart` checks that the seeded
  server answers an authenticated version query from the target device before
  launching the app. This fixture preflight has its own startup budget; the
  in-app check still uses the normal request deadline. The test drives
  first-run API-key setup, rejects and corrects a password, switches to that
  profile, searches and filters the seeded library, applies a server-saved sort preset,
  decodes authenticated video, seeks, and raises the scene panel by its handle
  to edit the rating. It checks resume in a new player session and verifies
  that reopening from the mini-player retains the active session, then browses
  the library tabs. A fresh server read checks the scene rating and playback
  checkpoint; teardown restores both rating and activity. Run it only against
  a seeded test server.
- `STASH_E2E_DELETE_FILES=true` selects the GUI deletion check. Run it only on
  a disposable seeded server with its own copy of the media: it deletes a file
  during playback, navigates forward and back with the player's transport
  controls, and verifies that returning to the list hides the deleted card
  without reshuffling the remaining scenes.
- The GUI test takes `STASH_URL`, `STASH_API_KEY`, `STASH_USERNAME`, and
  `STASH_PASSWORD` via `--dart-define`. It keeps profiles in memory and writes
  session cookies to a disposable support directory. The same workflow runs it
  on Linux and Windows (x64 and arm64), macOS (arm64), the iOS simulator, and
  the Android emulator (`http://10.0.2.2:9999`).
  On Windows CI, the workflow supplies `STASH_E2E_SUPPORT_DIR` and removes it
  after the app exits so open file handles cannot block in-app teardown.
  The iOS simulator boots during dependency setup. An active branch run is
  allowed to finish when a newer push queues another run. Pull request runs
  still cancel superseded runs.
- The web e2e test `integration_test/web_e2e_test.dart` runs under
  `flutter drive` and chromedriver in headless Chrome. It connects with an API
  key, checks that browser playback advances and pauses, and decodes the AVIF
  and JPEG XL images that `scripts/e2e_seed_extra_images.sh` adds to the
  seeded server, then logs in with a password and queries through the session
  cookie. The dev server proxies Stash (`test_driver/web_dev_config.yaml`) so
  the app and server share an origin. Set `STASH_EXTERNAL_HOST` to the
  browser origin (`http://localhost:8099`) when starting the web fixture:
  the proxy rewrites Host, and media credentials must never be forwarded to
  the private upstream origin. CI builds it as WebAssembly and passes
  `E2E_EXPECT_WASM`, so a JavaScript fallback fails. CI allows autoplay because synthetic
  taps are not user gestures. GUI e2e tests share
  `integration_test/e2e_helpers.dart`.
- Shared helpers live under `test/helpers/`; feature-specific fakes stay near
  their tests when reuse is not established.

### Required regression areas

Changes should select focused coverage from these areas:

- loading, empty, error, refresh, and pagination states;
- search/sort/filter persistence and saved-preset round trips;
- navigation tab mapping, scroll-to-top, random navigation, and key conflicts;
- scene details responsive layout, metadata mutation, and performer age;
- queue selection, next/previous, playback-end behavior, and failed transitions;
- inline/fullscreen/TikTok player ownership and cleanup;
- background playback, PiP, notification metadata, and seeking;
- cache clearing and configuration import rollback;
- Windows fullscreen restoration and Linux icon path resolution.

### Verification commands

`analysis_options.yaml` extends Flutter lints with strict typing, explicit future
handling (`unawaited_futures` and `discarded_futures`), `avoid_dynamic_calls`, and
`avoid_catching_errors`, `avoid_print`, `avoid_void_async`, `exhaustive_cases`, and
`avoid_catches_without_on_clauses`. Await work whose completion matters; use
`unawaited()` only for intentional background work, preserving its error handling.
Prefer typed exception catches. Intentional recovery boundaries that must also
handle cast, storage, or native-plugin errors use documented `on Object` catches.
Caught failures are recorded through `AppLogStore` when debug logging is enabled,
including recovery and cleanup paths. `addError` records the operation, exception
type, and stack trace, not raw exception payloads that can contain credentials,
authenticated URLs, or backup data. Cache workers forward their bounded log
entries to the main isolate so failures appear in the in-app log viewer.
Developer Settings can also auto-save the log on server errors (off by default,
requires debug logging). When a GraphQL request fails, including timeouts and
unreachable servers, `ServerErrorLogs` stores that error and the chosen number of
lines before it in secure storage. The error entry names the failure kind, HTTP
status and the server's message when it is short and passes the display filter.
Media request failures do not trigger a save. While debug logging is on, the same
failures also show a generic snackbar pointing to the debug log, without error
details and at most one at a time. Saves roll over across sessions, keeping the newest 20 logs and at most
about 256K characters, with lines clipped to 500, because Android loads the whole
value into its heap and kills the app when that fails. They are shown from the log
viewer. Log listeners are notified after the current build, never during it. Developer Settings has a button that deletes them all. Native
Android recovery failures use the platform logger with their stack traces.
Access JSON through typed maps/lists rather than dynamic member calls.

For documentation-only edits, run structural/link checks and `git diff --check`.
For code changes, run the narrowest relevant tests first, then broaden according
to risk:

```bash
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --split-per-abi
```

Platform-specific changes also require their host tests or a documented manual
acceptance pass. If a command cannot run on the current host, report that gap
instead of implying verification.

## Updating this specification

When behavior changes:

1. Edit the owning category rather than adding a dated duplicate.
2. Keep the goal and invariants concise; link to canonical code only when it
   materially improves navigation.
3. Remove requirements that are intentionally retired.
4. Put migration steps in an issue, plan, or pull request—not this document.
5. Verify headings, internal links, referenced local paths, and the final diff.
