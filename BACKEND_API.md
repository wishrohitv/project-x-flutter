# Backend API used by the app

The source of truth is the backend code in `Project-x/backend` (`routes/v1/`, `repository/`, `config/endpoints_permission.py`). This file lists what the app relies on.

## Conventions

- **Base URL:** `<BASE_API>/api/v1`. Media URLs in responses are absolute.
- **Success:** `{"data": ..., "message": "...", "code": 200}`. The `code` equals the HTTP status.
- **Errors:** `{"error": "BadRequestError", "description": "...", "code": 400}`. Some framework errors (404 unknown URL, 405, 413) are HTML pages; the app maps them by status.
- **Auth:** `Authorization: Bearer <access_token>`.
  - Access tokens last 30 minutes, refresh tokens 10 days.
  - Send `X-Client-Type: mobile` on login and refresh. With `web`, tokens are set as cookies instead of returned in the body.
  - Routes marked "optional" accept a token. A bad or expired token gets 401 there too; it doesn't fall back to guest access.
- **Errors you can get on any authenticated route:**
  - 403 "Account is not verified" (`AccountNotVerifiedError`)
  - 403 "Account is banned/suspended/deleted"
  - 401 "Token expired" / "Invalid token" / "No auth token found"
  - 401 "Invalid user role or route": the role isn't allowed. Follow, block, templates and people lists are for normal users (role 3) only.
- **Rate limits:** 5 requests per 60 s per path per IP, counted before auth.
  - The query string doesn't count, so all pages of `/feed` share one counter, and so do GET, PATCH and DELETE on the same path.
  - Search and trending allow 12. Auth and collection routes add 60 s for every request over the limit.
  - Over the limit: 429 "Rate limit exceeded ... try after N seconds".
- **Caching:** feeds, profile post lists and post details are cached for 100 to 300 s per viewer. Writes to posts, likes, bookmarks, reposts, templates and follows clear the affected caches.

## Shapes

**Post item** (feed, post detail, replies, profile lists, search, hashtags, collections):

```json
{
  "user": {"user_id": 1, "username": "a", "name": "A", "profile_img_url": "http://.../api/v1/user_profile/<file>"},
  "post": {
    "post_id": 5, "text": "hi #memes", "tags": "[\"memes\"]", "replying_to": ["b"],
    "file_type": "image", "file_extension": "png",
    "post_media_url": "http://.../api/v1/post_media/<file>",
    "visibility": true, "parent_post": 3, "created_at": "2026-12-01T10:00:00.123456+00:00",
    "age_rating": "pg13", "category": 1, "is_template": false,
    "like_count": 2, "repost_count": 0, "quote_count": 1, "bookmark_count": 1, "replies_count": 4,
    "is_liked": true, "is_bookmarked": false, "is_reposted": false
  }
}
```

- `tags` is the raw string the client sent, which the app sends as a JSON list.
- `file_type` is `image` (GIFs included) or `video`. For text-only posts it's null and `post_media_url` ends in `/null`.
- `parent_post` is the id of the quoted post, and is null for replies and normal posts.
- `quote_count` counts public, non-deleted quotes, the same posts `/posts/<id>/qouted-users` returns. `replies_count` counts every reply, private and deleted ones included, while `/posts/<id>/replies` lists only public, non-deleted replies.
- `age_rating` is `pg13` or `NSFW`. The `is_*` flags are false for guests.

**User object** (`/users/<username>`, `/auth/c/user`):
- Fields: `user_id`, `username`, `name`, `email` (only on your own profile; always empty on `/auth/c/user`), `join_date`, `role` (a name such as `user`), `account_status`, `bio`, `country`, `profile_img_url`, `follower_count`, `following_count`, `post_count` (includes replies), `is_following`.

**User list item:** `user_id`, `username`, `name`, `profile_img_url`, `is_following` (whether you follow them), plus `file_extension` and `file_type` of the avatar.

**Collection:** `id`, `name`, `description`, `owner`, `created_at`, `updated_at`, `post_count`.

## Auth

| Method and path | Auth | Request | Response `data` and errors |
|---|---|---|---|
| POST `/auth/signup` | none | JSON `name?`, `username`, `email`, `password_1`, `password_2`, `country?` | 201 `{id, name, username, email, join_date, role, account_status}`. No tokens and no email. 400: missing fields, passwords differ, "User already exists". |
| POST `/auth/login` | none | JSON `username` or `email`, plus `password` | 200 `{user_id, username, access_token, refresh_token}`. 404 "User not found". 403 "Invalid password" or account status. Unverified accounts can log in; their other requests then return 403. |
| POST `/auth/refresh` | none | Header `X-Refresh-Token` | Same as login. The old refresh token is revoked. 401 "Invalid refresh token" / "Refresh token expired". |
| POST `/auth/logout?all_device=true\|false` | required | Header `refresh-token` | 200. Revokes this session or all sessions. |
| POST `/auth/otp/generate` | none | JSON `user_id` (or `username`) | 200. Emails a 6-digit code valid for 10 minutes. 400 "User already verified". 429: 3 per 30 s per account, 6 per day per IP. |
| POST `/auth/otp/verify` | none | JSON `user_id`, `otp` | 200 and the account is verified. Each code works once. 400 "OTP expired" / "Invalid OTP". |
| GET `/auth/c/user` | required | none | The signed-in user's user object. |
| POST `/auth/password/forgot` | none | JSON `username` or `email` | 200 `{user_id}`. Emails a 6-digit code. 404, 403, 429. |
| POST `/auth/password/reset` | none | JSON `username` or `email`, `otp`, `password_1`, `password_2` (8+ ASCII characters) | 200. Signs out all sessions and verifies the account. 400 "Reset code expired" / "Invalid reset code" / password errors. |

## Users

| Method and path | Auth | Request | Response `data` and errors |
|---|---|---|---|
| GET `/users/<username>` | optional | none | User object. 404 "User does not exist". |
| PUT `/users` | required | JSON `name?` (max 30), `bio?` (max 400), `country?` (max 40), `age?` | 201. Only the fields sent change. An empty string clears bio or country. |
| PUT `/users/profile_img` | required | Multipart field `file`: JPEG, PNG, WebP or GIF, up to 2 MB, with a real file extension | 201 `{}`. Read the new URL from `GET /users/<username>`. |
| POST / DELETE `/users/<id>/follow` | required | none | 201 `{is_following}`. 409 when already in that state or when following yourself. |
| GET `/users/<id>/followers`, `/users/<id>/followings` | required | `limit` 1–30, `offset` | List of user items. |
| GET `/users/<id>/blocked` | required, owner only | `limit` 1–30, `offset` | List of user items. 403 for anyone else. |
| POST / DELETE `/users/<id>/block` | required | none | 201 or 200 `{is_blocked}`. 409 when already in that state. |
| POST `/users/<id>/report` | required | JSON `reason` (free text, max 500) | 201. |

## Feed

| Method and path | Auth | Request | Response `data` |
|---|---|---|---|
| GET `/feed` | optional | `limit` 1–30, `offset`, `template=true` | Public posts and quotes, newest first. With `template=true`, only templates. |
| GET `/feed/followings` | required | `limit` 1–30, `offset` | Public posts by people you follow. |

## Posts

| Method and path | Auth | Request | Response `data` and errors |
|---|---|---|---|
| POST `/posts` | required | Multipart: `post_title`, `post_visibility` (`true`/`false`), `post_tags` (JSON list, max 100 characters), `post_replying_to` (JSON list), `age_rating` (`pg13`/`nsfw`), file `files`. Query: `is_reply=true&parent_post_id=<id>` for a reply, `is_reply=false&parent_post_id=<id>` for a quote. | 200 `{}` (no post is returned). 400: no text and no file, unsupported type, too large. Files: JPEG, PNG, WebP or GIF up to 5 MB; MP4 up to 20 MB; the whole request up to 20 MB. |
| GET `/posts/<id>` | optional | none | Post item. 404 "Post not found". 403 "Post is private". |
| PATCH `/posts/<id>` | owner | JSON `title?`, `tags?` (string or list), `age_rating?`, `visibility?` | 200. Text can't be cleared. 401 when you aren't the owner. |
| DELETE `/posts/<id>` | owner | none | 201 (soft delete). |
| GET `/posts/<id>/replies` | optional | `limit`, `offset` | Public replies, newest first. |
| POST or DELETE `/posts/<id>/like`, `/bookmark`, `/repost` | required | none | 201 `{is_liked}`, `{is_bookmarked}` or `{is_reposted}`. Both verbs toggle, so read the state from the response. |
| POST or DELETE `/posts/<id>/template` | owner, role user | none | 200 `{is_template}`. Both verbs toggle. |
| POST `/posts/<id>/report` | required | JSON `reason` (free text) | 201. |
| GET `/posts/<id>/liked-users`, `/bookmarked-users`, `/reposted-users`, `/qouted-users` | required | `limit` 1–19, `offset` | List of user items. "qouted" is the backend's spelling. |
| GET `/posts/<username>` | optional | `limit`, `offset`, `order_by=latest` | The user's posts and quotes (no replies). Private posts are shown only to their owner. |
| GET `/posts/<username>/replies` | optional | same | The user's replies. |
| GET `/posts/<username>/templates` | optional | same | The user's templates. |
| GET `/posts/<username>/liked`, `/posts/<username>/bookmarked` | required | `limit`, `offset` | Posts that user liked or bookmarked. |

## Collections

All collection routes require auth and work only on your own collections. A collection you don't own returns 404 "Collection not found".

| Method and path | Request | Response `data` and errors |
|---|---|---|
| GET `/collections/list/<user_id>` | none | Your collections, most recently updated first. 403 for another user's id. |
| GET `/collections/<id>` | `limit` 1–30, `offset` | `{collection, posts: [post items]}`. |
| POST `/collections` | JSON `name` (max 200), `description?` (max 500) | 201 collection. |
| PATCH `/collections/<id>` | JSON `name`, `description` (an empty string clears it) | Collection. |
| DELETE `/collections/<id>` | none | 200. |
| POST `/collections/<id>/<post_id>` | none | 201. 404 "Post not found". 409 "Post is already in this collection". |
| DELETE `/collections/<id>/<post_id>` | none | 200. |

## Search and trending

| Method and path | Auth | Request | Response `data` |
|---|---|---|---|
| GET `/search` | required | `q`, `filter_by=post\|people\|all`, `limit` 1–10, `offset` | `post`: post items (public, not replies). `people`: `{user_id, username, name, profile_img_url, is_following}`. `all`: the suggestion list. |
| GET `/search/suggestion` | none | `q` | Up to 20 `{user_id, username, name, profile_img_url}`. |
| GET `/trending` | none | none | The 20 most used hashtags in public posts, as `[{word, occur}]` (words without `#`, lowercased). |
| GET `/trending/people` | optional | `limit` 1–20 (default 5) | User list items (with `is_following`) for active, verified accounts, ranked by what they got from others in the last 7 days: new followers ×3, replies and quotes ×2, reposts ×2, likes on public posts ×1. Ties go to the most followed. Signed-in users don't get themselves or accounts blocked either way. 400 for a `limit` out of range. |
| GET `/trending/<tag>/post` | optional | `limit` 1–10, `offset` | Public posts whose text or tags contain the tag. Send the tag without `#`. |

## Media

| Method and path | Auth | Notes |
|---|---|---|
| GET `/post_media/<file>` | none | Post media. 404 when missing. |
| GET `/user_profile/<file>` | none | Profile pictures. Unknown files return the default picture. |
| GET `/users/<username>/avatar` | none | 302 redirect to the profile picture. |

Paths that try to leave these folders are refused.

## Not covered here

Notification routes (`/notifications`, `/notifications/unread-count`, `/notifications/<id>/clicked`) and the Socket.IO server exist, but this rebuild left them unchanged.
