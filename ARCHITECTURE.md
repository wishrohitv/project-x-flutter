# Architecture

## Layers

```
Screens and widgets
      │  read state, dispatch actions
Cubits and blocs        (per screen, plus a few app-wide ones)
      │  call
Repositories            (one per feature; parse JSON into models)
      │  call
ApiClient               (HTTP, tokens, refresh, typed errors)
      │
Backend /api/v1
```

- **Screens** build UI and navigate with the `Routes` helpers.
- **Cubits and blocs** hold screen state. Most are created by the screen that uses them and closed when it closes. This keeps two profile screens on the stack from sharing data.
- **Repositories** (`features/*/data/repositories/`) call `ApiClient` and return models from `core/shared/model/`: `PostModel`, `UserModel`, `UserSummary`. Parsing is lenient (`json_utils.dart`), so a missing or mistyped field never crashes a list.
- **`ApiClient`** (`core/data/networks/api_client.dart`) is the only place that talks HTTP.

## ApiClient and errors

- It sends JSON bodies with `Content-Type`, multipart uploads from in-memory bytes (`UploadFile`), and query parameters built with `Uri.replace`, so `#` and `&` are encoded.
- It adds `Authorization: Bearer <token>` only to requests for the API's own base URL, never to other hosts.
- It sends `X-Client-Type: mobile` on every request. The backend returns tokens in the response body only for that value.
- It decodes bodies as UTF-8 (the backend's JSON has no charset).
- Every non-2xx response and every failure becomes a typed `AppErrors`, with a message that is safe to show (`errorMessage(e)`):

  | Status | Error |
  |---|---|
  | 400, 415, 422 | `BadRequestError` |
  | 401 | `UnAuthorizedError` |
  | 403 | `ForbiddenError`, or `AccountNotVerifiedError` for unverified accounts |
  | 404 | `ResourceNotFoundError` |
  | 409 | `ConflictError` |
  | 413 | `PayloadTooLargeError` |
  | 429 | `RateLimitError` |
  | 5xx | `InternalServerError` |
  | timeout or offline | `InternetConnectionError` |

  HTML error pages are handled too.
- `ApiRequests` is a thin wrapper kept only for the unchanged notification code.

## Sessions

- **Storage:** tokens live in SharedPreferences (`LocalStorageProvider`), which is local storage on the web.
- **Refresh:** on a 401, `ApiClient` refreshes once (`POST /auth/refresh` with `X-Refresh-Token`) and retries the request.
  - Concurrent 401s share one refresh request, because the backend revokes a refresh token as soon as it's used.
  - A request that was already in flight when another request refreshed just retries with the new token.
- **Expiry:** if the refresh token is rejected, the tokens are cleared and `ApiClient.onSessionExpired` fires. `AuthBloc` then switches the app to guest mode and says the session expired.
- **Temporary failures:** if the refresh fails for a temporary reason (offline, rate limited, server error), the session is kept and the error is shown.
- **Startup:** `AuthBloc` dispatches `AuthStarted` and loads `/auth/c/user`.
  - Until that finishes, `AppUserCubit` is in `AppUserCheckingState` and the router shows the splash screen.
  - A network error keeps the tokens and shows "Try again" on the splash screen instead of logging out.
- **Unverified accounts:** login succeeds, then `/auth/c/user` returns `AccountNotVerifiedError`. The bloc holds the tokens in memory and opens the email-code screen. After verification it saves them and signs in.

## Router

`AppRouter` (`core/router/router.dart`) owns the `GoRouter` and re-runs redirects whenever `AppUserCubit` changes.

- **While checking:** every location redirects to `/splash?from=<location>`, then back to it.
- **Guests** can open everything except the paths in `Routes.requiresLogin`: notifications, collections, the composer, saved posts, settings subpages, search results, engagement lists and connections. Those redirect to `/login?from=...`.
- **After login:** the router moves to `from`, but only if it's a path inside the app.
- **Signed-in users** are sent away from the auth screens.
- **Deep links and refresh:** every screen can be rebuilt from its URL alone (`/post/:id`, `/<username>`, `/collection/:id`, `/search/results?q=`, `/media?url=`, ...), so a browser refresh, a shared link or back/forward on the web never loses data. `extra` is only a shortcut, for example to show a post instantly while it reloads.
- **Web URLs:** `main.dart` calls `usePathUrlStrategy()`, so addresses have no `#`. `GoRouter.optionURLReflectsImperativeAPIs` is on, so `push` updates the address bar too, and it always shows the page on screen. The web server must answer every app path with `index.html` (see the README).
- **Profiles** live at the root: `/<username>`, plus `/<username>/followers` and `/<username>/following` (an optional `?id=` saves one profile request). These routes are declared last, because `/:username` matches any single path segment. Usernames in `Routes.reservedNames` (the app's own first path segments, such as `settings`) get `/profile/<username>` instead. `Routes.profile` and `Routes.connections` pick the right form, and `router_test.dart` checks that every fixed first segment is reserved.
- **Unknown paths** show a "This page doesn't exist" screen.
- **Layout shell:** a `ShellRoute` puts `AppLayout` (`core/shared/widgets/app_layout.dart`) around the tabs and every page opened on top of them. The splash screen, the auth screens and the media viewer sit outside the shell and fill the window. By window width:

  | Width | Layout |
  |---|---|
  | below 600 px | the page fills the window; the tabs add a bottom bar and a drawer |
  | 600 px (`wideLayoutWidth`, `isWideLayout`) | an 80 px icon-only sidebar, then the page |
  | 750 px | the sidebar has labels (240 px) |
  | 1024 px | the side panel (`TrendsPanel`, 290 to 350 px) after the page |

  The page column is at most 600 px. The sidebar, the page and the panel are centered as one group, so extra width goes to the window's edges and never between the columns. The page column draws the lines on both sides.
- **Sidebar:** tab items switch tabs with `go`, which also closes pages opened on top. Bookmarks, Profile and Settings open with `pushReplacement` when a page is already on top, so sidebar pages don't pile up, and with `push` otherwise. The highlighted item follows the router's current path.
- **Side panel:** `TrendsPanel` (`features/search/presentation/widgets/`) shows a search box (`PanelSearchBox`, with a people dropdown), trending people (`/trending/people`) and trending hashtags (`/trending`). It hides the box on the search pages and the hashtags on the search tab, which lists them already. `TrendsCubit` is app-wide, so resizing doesn't reload it: it asks again only for lists that are missing, failed or older than five minutes, and reloads people when the signed-in user changes.
- **Tabs:** a `StatefulShellRoute` inside the shell holds Home, Search, Notifications and Collections. On narrow windows `MainNavigationScreen` adds the bottom bar, the drawer and the new-post button. On wide windows the sidebar replaces all three.
- **Top-left corner:** pages opened on top of the tabs use `AppBackButton`. It goes back, or to the home feed when there's nothing to go back to (after a refresh or from a shared link). Tab pages show the drawer avatar on narrow windows and nothing on wide ones (`tabBarLeading`).

## Shared stores

Two app-wide cubits keep data consistent across screens.

**`PostStoreCubit`** (`features/domains/posts/cubit/`)
- Holds the newest copy of every post the app has loaded.
- Lists keep their own snapshots, and widgets render `store.state.resolve(post)`. So a like on the feed also shows on the post screen, the profile and search.
- Like, bookmark and repost update optimistically, then take the server's answer: the backend toggles on both POST and DELETE, so its response decides the final state. Failures roll back.
- A second tap while a request is pending is ignored.
- It also tracks deleted posts (lists hide them), posts that can't be loaded (quoted posts show "This post isn't available"), and `createdCount`, which tells the home feed to reload after you publish.
- After you publish, `replyAdded` and `quoteAdded` raise the counts on the target post. Private quotes aren't counted, matching the server's `quote_count`.
- **Reply bar to editor:** expanding the reply bar passes its text and media to `/compose` as a `ComposeDraft` in `extra`. When the editor closes, the reply was either posted or discarded, so the bar empties either way. A browser refresh of the editor drops `extra`, so it starts empty.

**`UserRelationsCubit`** (`features/domains/user/cubit/`)
- Holds follow and block state by user id, plus a follower-count delta.
- Follow buttons, profile counts and lists agree everywhere. A 409 response is treated as "already in that state".
- Posts by users you blocked are hidden from lists.

Both stores report errors and confirmations on streams that `main.dart` shows as snackbars through `rootMessengerKey`. Both are cleared when the signed-in user changes.

## Lists and pagination

- **`PagedCubit<T>`** (`core/shared/pagination/`) does offset pagination.
  - `load()` runs once; `refresh()` starts over and drops responses from older requests; `loadMore()` is ignored while busy, after an error, or after a short page.
  - Items are de-duplicated by id, and the next offset follows what the server returned.
- **`PagedListView<T>`** renders loading, error, empty and end-of-list states. It loads the next page when the footer comes into view.
- **`PostListView`** adds post cards and the deleted/blocked filters. `createPostPager` feeds every page into `PostStoreCubit`.
- **Rate limits:** the backend allows 5 requests per minute on most paths, so screens load each list once, keep it across tab switches, and debounce typing (400 ms).

## Media

- `MediaPicker` (`core/shared/media/media_picker.dart`) returns an `UploadFile` (bytes, name, MIME type) on every platform.
- Photos and videos come from `image_picker`. Camera capture uses the system camera on phones and the webcam (`camera`) on the web.
- Files are checked against the backend limits before upload: JPEG, PNG, WebP or GIF up to 5 MB; MP4 up to 19 MB; profile pictures up to 2 MB.
- Previews use `Image.memory`. Nothing uses `dart:io`, so all of it works in Chrome.
- Post videos use `video_player` through a `VideoSession` (`core/shared/widgets/post_card/video_session.dart`), one per video URL. It starts on the first tap, muted and without looping, and is shared by every `PostVideoPlayer` of that URL, so a video started in the feed keeps playing on the post's page and back.
- A player is in view while at least half of it is on screen (`visibility_detector`) and its page is visible: navigators and the tab shell turn `TickerMode` off for covered pages and hidden tabs. The most recent player in view shows the picture. When none is, the session ends: the video stops, is released, and every player shows its poster again.
- The picture moves between players with a `GlobalKey`, so Flutter moves the existing view instead of building a new one, and on the web the same `<video>` element keeps playing without reloading. It's wrapped in `ExcludeSemantics`: moving a view with its semantics nodes broke the web engine's accessibility tree.
- Media marked sensitive is blurred until tapped.

## Theme and layout

- `core/themes/theme.dart` builds the light and dark themes from one function. Use `colorScheme.primary`, not `primaryColor`.
- The theme mode (system, light or dark) is saved by `AppThemeCubit`.
- `AppScrollBehavior` lets a mouse drag lists, so pull-to-refresh works in desktop browsers.

## Conventions

- **Folders:** feature-first, `features/<feature>/data/{models,repositories}` and `presentation/{bloc|cubit,screens,widgets}`. Cross-feature state lives in `features/domains/`, and shared UI in `core/shared/widgets/`.
- **Navigation:** only through `Routes` builders plus `context.push`, `go` and `pop`. Pages opened on top of the tabs put `AppBackButton` in their app bar.
- **Async UI:** after an `await` in UI code, check `mounted`. Dispose controllers and gesture recognizers. Icon-only buttons have tooltips.
- **Errors:** show them with `errorMessage(e)`. Screens never parse error bodies.
