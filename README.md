# memer.in

A Flutter client for memer.in, a social app for sharing memes. It runs on Android, iOS and the web. The team tests it in Chrome.

## Features

- **Accounts:** sign up with email verification (6-digit code), log in with a username or email, reset a forgotten password, log out of this device or all devices.
- **Guest browsing:** without an account you can read the For you and Templates feeds, posts, profiles and hashtag feeds. Anything else asks you to log in.
- **Feeds:** For you, Following and Templates tabs with infinite scroll and pull-to-refresh (it also works with a mouse).
- **Posts:** text with @mentions and #hashtags, one image, GIF or MP4 video, public or private, optional "sensitive" flag. You can reply, quote, repost, like and bookmark, and the owner can edit, delete or mark a post as a meme template.
- **Composer:** mention and hashtag suggestions, photo, video and camera (webcam on the web), size and type checks before upload.
- **Post screen:** replies, a full-screen image viewer, and repost, quote, like and bookmark counts. Each count opens the list of people behind it.
- **Videos:** load on the first tap, start muted and play once (a replay button appears at the end). A video playing in the feed keeps playing, from the same moment, when you open its post, and back in the feed. When it's out of view (scrolled away, covered by another page, or in a hidden tab), it stops and goes back to its start.
- **Replying:** the reply bar under a post can open the full editor, and the text and media go with it. Posting there or going back (and confirming the discard) empties the bar.
- **Sharing:** copy link, the system share sheet, X, Facebook, WhatsApp, Reddit and Telegram.
- **Profiles:** at `/<username>`, for example `/wishrohitv`. Posts, replies, templates, and liked posts (your own profile only), followers and following lists, follow, block and report, and editing your name, bio, country and photo.
- **Collections:** create, rename and delete collections, save a post to one from its menu, and remove posts.
- **Search:** people suggestions while typing, post and people results, and trending hashtags.
- **Settings:** a system/light/dark theme, blocked accounts, and the terms link.
- **Layout:** windows narrower than 600 px get a bottom bar and a drawer. From 600 px a sidebar stays in place on every page (feeds, posts, profiles, settings), icons only at first and with labels from 750 px. From 1024 px a side panel follows the page: a search box with people suggestions, trending people and trending hashtags. The columns sit side by side and are centered together.
- **Web addresses:** every page has its own URL without a `#` (`/home`, `/post/6`, `/wishrohitv/followers`), and the address bar follows every page you open. Refresh, shared links and back/forward all work.

Notifications (the tab, push messages, Socket.IO) were left out of this rebuild and still use the old code.

## Tech stack

| Area | Packages |
|---|---|
| State | `flutter_bloc`, `bloc`, `bloc_concurrency`, `equatable` |
| Navigation | `go_router` (a `ShellRoute` for the sidebar layout around a `StatefulShellRoute` for the tabs), `flutter_web_plugins` (URLs without `#`) |
| Networking | `http` behind one `ApiClient` (`lib/core/data/networks/api_client.dart`) |
| Media | `image_picker`, `camera` (webcam on the web), `video_player`, `visibility_detector` (pauses videos that leave the screen), `cached_network_image_ce` |
| Sharing and links | `share_plus`, `url_launcher` |
| Storage and config | `shared_preferences`, `flutter_dotenv` |
| Icons and fonts | `lucide_icons_flutter`, `enefty_icons`, Epilogue and Manrope |
| Notifications (unchanged) | `socket_io_client`, `firebase_core`, `firebase_messaging`, `flutter_local_notifications` |

## Getting started

1. **Run the backend.** Start the Flask backend in `Project-x/backend` (`python app.py`). It listens on port 5000.
2. **Create `.env`** in this folder. It's bundled with the app, so don't put secrets in it:

   ```
   BASE_API=http://127.0.0.1:5000
   # Optional:
   # APP_URL=https://memer.in        # base of shared links (on the web it defaults to the page's origin)
   # TERMS_URL=https://memer.in/terms
   ```

3. **Install packages:** `flutter pub get`
4. **Run in Chrome:** `flutter run -d chrome`

   `web_dev_config.yaml` serves the app at `http://127.0.0.1:8000`. That is the origin the backend allows in its CORS setting (`ORIGINS` in the backend's `.env`). Open the app at `127.0.0.1`, not `localhost`, or the browser will block every request. To use another origin, add it to the backend's `ORIGINS`.

## Hosting the web build

`flutter build web` writes the app to `build/web`. The app uses path URLs (`/wishrohitv`, not `/#/wishrohitv`), so the web server must answer every path that isn't a file with `index.html`. Otherwise refreshing a page or opening a shared link returns 404. `flutter run` already does this.

- nginx: `location / { try_files $uri $uri/ /index.html; }`
- Firebase Hosting: `"rewrites": [{"source": "**", "destination": "/index.html"}]` in the `hosting` section of `firebase.json`

Serve the app from the site root, because share links are built from the page's origin (or from `APP_URL`). Add the site's origin to the backend's `ORIGINS`.

## Project structure

```
lib/
├── main.dart              App-wide providers, theme, router, snackbars
├── core/
│   ├── constants/         Config (.env values, share links)
│   ├── cubits/            AppUserCubit (who is signed in), AppThemeCubit
│   ├── data/              ApiClient, token storage, UploadFile
│   ├── router/            Routes (path builders) and the GoRouter setup
│   ├── shared/            Models, pagination, media picker, utils, shared widgets (AppLayout sidebar, AppBackButton)
│   ├── services/          Socket.IO and local notifications (unchanged)
│   └── themes/            Light and dark themes, scroll behavior
└── features/
    ├── auth/              Login, signup, email code, password reset, splash
    ├── domains/           Cross-feature state: PostStoreCubit, UserRelationsCubit
    ├── home/              Feeds
    ├── post/              Post screen, composer, engagement lists, media viewer
    ├── profile/           Profile, edit profile, followers/following, saved posts
    ├── search/            Search, results, hashtag feeds
    ├── collection/        Collections tab, collection screen, save-to-collection sheet
    ├── navigation/        Tab shell (bottom bar and drawer on narrow windows)
    ├── settings/          Settings and blocked accounts
    └── notification/      Unchanged
```

Each feature uses `data/` (models, repositories) and `presentation/` (bloc or cubit, screens, widgets). [ARCHITECTURE.md](ARCHITECTURE.md) explains how the parts fit together. [BACKEND_API.md](BACKEND_API.md) documents the endpoints the app uses.

## Testing

```
flutter test --concurrency=1
flutter analyze
```

The tests cover the API client, models, the post and user stores, the composer and reply bar, pagination, routes and the router's route table, validators, the post list, the layout breakpoints, the side panel and its search box, video playback, and the post stats row. `--concurrency=1` keeps memory use low on small machines.

## Known limitations

- **Rate limits.** Most backend routes allow 5 requests per minute per path per IP (search and trending allow 12). The app avoids repeat requests, but fast scrolling or refreshing can still show "You're going too fast" for up to a minute.
- **Social login** (Google, X) is not available because the backend has no endpoints for it.
- **Upload progress** shows a spinner, not a percentage. On the web the browser sends the whole file in one step.
- **Video and image limits:** MP4 only, up to 19 MB. Images up to 5 MB. Profile pictures up to 2 MB.
- **Web sessions** keep their tokens in local storage. The backend also supports HttpOnly cookies, which would be safer on the web, but that needs HTTPS.
- **Fonts** are bundled in the regular weight only, so bold text is synthesized.
- **Flutter's new standalone `material_ui` package** isn't adopted yet, so `flutter analyze` reports deprecation infos for `package:flutter/material.dart`.
- **A debug-only accessibility error.** In a debug build, turning on Flutter's accessibility mode while a profile is open logs "RenderBox.size accessed beyond the scope of resize, layout, or permitted parent access" from Flutter's `SliverResizingHeader`, which reads its child's size while laying out a prototype. It's a Flutter bug: the page keeps working, and release builds skip this check.
