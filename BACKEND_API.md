## Backend API Reference

This section documents the current backend API contract used by the upstream Project-X backend. The API is mounted under `/api/v1`.

### Base URL

```text
http://vps.memer.in/api/v1
```

### Response Conventions

Successful JSON responses follow this envelope:

```json
{
  "data": {},
  "message": "Request successful",
  "code": 200
}
```

`code` is the HTTP status code. A request is considered successful when `code` is between 200 and 299.

Error responses use this format:

```json
{
  "error": "ErrorTypeName",
  "description": "Error description",
  "code": 400
}
```

---

### Authentication

#### POST `/auth/signup`

**Request Body:**

```json
{
  "name": "John Doe",
  "username": "johndoe",
  "email": "john@example.com",
  "password_1": "password123",
  "password_2": "password123",
  "country": "India"
}
```

`country` is optional in the current handler; if missing it defaults to `"world"`.

**Success Response (201):**

```json
{
  "data": {
    "id": 123,
    "name": "John Doe",
    "username": "johndoe",
    "email": "john@example.com",
    "join_date": "2024-01-01T00:00:00+00:00",
    "role": 3,
    "account_status": "active"
  },
  "message": "User created successfully",
  "code": 201
}
```

**Error Responses:**

| Code | Error | Message |
|---|---|---|
| 400 | BadRequestError | `username, email and password are required` |
| 400 | BadRequestError | `Confirmation passwords did not match` |

---

#### POST `/auth/login`

**Request Body:**

```json
{
  "username": "johndoe",
  "password": "password123"
}
```

Or:

```json
{
  "email": "john@example.com",
  "password": "password123"
}
```

**Success Response (200):**

```json
{
  "data": {
    "user_id": 123,
    "username": "johndoe",
    "access_token": "eyJhbGci...",
    "refresh_token": "eyJhbGci..."
  },
  "message": "Logged in successfully",
  "code": 200
}
```

**Error Responses:**

| Code | Error | Message |
|---|---|---|
| 400 | BadRequestError | `Username or email is required` |
| 400 | BadRequestError | `Password is required` |
| 404 | ResourceNotFoundError | `User not found` |
| 403 | ForbiddenError | `User is suspended` |
| 403 | ForbiddenError | `User is banned` |
| 403 | ForbiddenError | `Invalid password` |

---

#### POST `/auth/logout`

**Headers:**

```text
x-refresh-token: <refresh_token>
```

**Query Params:**
- `all_device` (optional): `true` to log out from all devices

**Success Response (200):**

```json
{
  "data": {"message": "Logged out successfully"},
  "message": "Logged out successfully",
  "code": 200
}
```

**Error Responses:**

| Code | Error | Message |
|---|---|---|
| 404 | ResourceNotFoundError | `User session not found` |

---

#### POST `/auth/refresh`

**Headers:**

```text
x-refresh-token: <refresh_token>
```

Or cookie:

```text
refresh-token: <refresh_token>
```

**Success Response (200):**
Same shape as login response with refreshed tokens.

---

#### POST `/auth/otp/generate`

**Request Body:**

```json
{
  "user_id": 123
}
```

**Success Response (200):**

```json
{
  "data": {"message": "OTP generated successfully"},
  "message": "OTP generated successfully",
  "code": 200
}
```

**Error Responses:**

| Code | Error | Message |
|---|---|---|
| 404 | ResourceNotFoundError | `User not found` |
| 400 | BadRequestError | `User already verified` |
| 429 | RateLimitExceededError | `Rate limit exceeded` |

---

#### POST `/auth/otp/verify`

**Request Body:**

```json
{
  "user_id": 123,
  "otp": "1234"
}
```

**Success Response (200):**

```json
{
  "data": {"message": "OTP verified successfully"},
  "message": "OTP verified successfully",
  "code": 200
}
```

---

#### GET `/auth/c/user`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Success Response (200):**

```json
{
  "data": {
    "user_id": 123,
    "name": "John Doe",
    "username": "johndoe",
    "email": "john@example.com",
    "join_date": "2024-01-01T00:00:00+00:00",
    "role": 3,
    "account_status": "active",
    "bio": "Meme creator",
    "country": "India",
    "profile_img_url": "https://...",
    "follower_count": 100,
    "following_count": 50,
    "is_following": false
  },
  "message": "Fetched user detail successfully",
  "code": 200
}
```

---

### Users

#### GET `/users/<string:username>`

**Headers:**

```text
Authorization: Bearer <access_token> (optional)
```

**Query Params:**
- `user_id` (optional)
- `email_id` (optional)
- `username` can also be read from the query path as the handler accepts the route parameter

**Success Response (200):**
Same shape as `/auth/c/user`.

---

#### GET `/users/<string:username>/avatar`

Publicly accessible route that returns the user avatar asset. It is rate-limited and not wrapped in the standard JSON envelope.

---

#### PUT `/users`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Request Body:**

```json
{
  "name": "John Doe",
  "bio": "Updated bio",
  "country": "USA",
  "age": 25
}
```

**Success Response (201):**

```json
{
  "data": {},
  "message": "user updated successfully",
  "code": 201
}
```

---

#### PUT `/users/profile_img`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Form Data (multipart/form-data):**
- `file`: profile image file

**Validation in handler:**
- MIME must be in the allowed profile mime list
- Size must be within the configured limit
- File is uploaded to Cloudinary or local storage depending on configuration

**Success Response (201):**

```json
{
  "data": {},
  "message": "profile image updated successfully",
  "code": 201
}
```

---

#### POST `/users/<int:user_id>/follow`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Success Response (201):**

```json
{
  "data": {"is_following": true},
  "message": "follower added successfully",
  "code": 201
}
```

**Error Responses:**

| Code | Error | Message |
|---|---|---|
| 409 | ConflictError | `User cannot follow himself` |
| 409 | ConflictError | `User already follows requested user` |

---

#### DELETE `/users/<int:user_id>/follow`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Success Response (201):**

```json
{
  "data": {"is_following": false},
  "message": "user unfollows requested user",
  "code": 201
}
```

---

#### GET `/users/<int:user_id>/followers`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Query Params:**
- `limit` (default: 10, max 30)
- `offset` (default: 0)

**Success Response (200):**

```json
{
  "data": [
    {
      "user_id": 456,
      "username": "follower1",
      "name": "Follower One",
      "profile_img_url": "https://...",
      "is_following": false
    }
  ],
  "message": "Fetched data",
  "code": 200
}
```

---

#### GET `/users/<int:user_id>/followings`

Same shape as followers.

---

#### GET `/users/<int:user_id>/blocked`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Query Params:**
- `limit` (default: 10, max 30)
- `offset` (default: 0)

**Success Response (200):**

```json
{
  "data": [
    {
      "user_id": 456,
      "username": "blocked_user",
      "name": "Blocked User",
      "profile_img_url": "https://...",
      "is_following": false
    }
  ],
  "message": "Fetched data",
  "code": 200
}
```

---

#### POST `/users/<int:user_id>/block`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Success Response (201):**

```json
{
  "data": {"is_blocked": true},
  "message": "User blocked successfully",
  "code": 201
}
```

---

#### DELETE `/users/<int:user_id>/block`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Success Response (200):**

```json
{
  "data": {"is_blocked": false},
  "message": "User unblocked successfully",
  "code": 200
}
```

---

#### POST `/users/<int:user_id>/report`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Request Body:**

```json
{
  "reason": "Spam content"
}
```

**Success Response (201):**

```json
{
  "data": {},
  "message": "User reported successfully",
  "code": 201
}
```

---

### Feed

#### GET `/feed`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Query Params:**
- `offset` (default: 0)
- `limit` (default: 10, max 30)
- `category` (default: `[1]`)
- `template` (default: `false`)

**Success Response (200):**

```json
{
  "data": [
    {
      "user": {
        "profile_img_url": "https://...",
        "username": "johndoe",
        "user_id": 123
      },
      "post": {
        "post_id": 456,
        "text": "Great meme!",
        "tags": ["funny", "meme"],
        "replying_to": ["johndoe"],
        "file_type": "image",
        "file_extension": "jpg",
        "visibility": true,
        "parent_post_id": null,
        "created_at": "2024-01-01T00:00:00+00:00",
        "age_rating": "pg13",
        "category": 1,
        "is_template": false,
        "is_deleted": false,
        "post_media_url": "https://...",
        "like_count": 10,
        "repost_count": 2,
        "bookmark_count": 5,
        "replies_count": 3,
        "is_liked": false,
        "is_bookmarked": false,
        "is_reposted": false
      }
    }
  ],
  "message": "Home feed fetched successfully",
  "code": 200
}
```

---

#### GET `/feed/followings`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Query Params:**
- `offset` (default: 0)
- `limit` (default: 10, max 30)

**Success Response (200):**
Same `data` array structure as `/feed`.

---

### Posts

#### GET `/posts/<string:username>`

**Headers:**

```text
Authorization: Bearer <access_token> (optional)
```

**Query Params:**
- `order_by` (default: `latest`): `latest` or `popular`
- `limit` (default: 10)
- `offset` (default: 0)

**Success Response (200):**

```json
{
  "data": [
    {
      "user": {
        "user_id": 123,
        "username": "johndoe",
        "profile_img_url": "https://..."
      },
      "post": {
        "post_id": 456,
        "text": "Great meme!",
        "created_at": "2024-01-01T00:00:00+00:00"
      }
    }
  ],
  "message": "Fetched user's post",
  "code": 200
}
```

---

#### GET `/posts/<string:username>/replies`

Same response envelope as the user posts endpoint.

**Query Params:**
- `order_by` (default: `latest`)
- `limit` (default: 10)
- `offset` (default: 0)

---

#### GET `/posts/<string:username>/bookmarked`

Same response shape as `/posts/<string:username>`.

---

#### GET `/posts/<string:username>/liked`

Same response shape as `/posts/<string:username>`.

---

#### GET `/posts/<string:username>/templates`

Same response shape as `/posts/<string:username>`.

---

#### GET `/posts/<int:post_id>`

**Headers:**

```text
Authorization: Bearer <access_token> (optional)
```

**Success Response (200):**

```json
{
  "data": {
    "user": { "user_id": 123, "username": "johndoe", "profile_img_url": "https://..." },
    "post": { "post_id": 456, "text": "Great meme!", "created_at": "2024-01-01T00:00:00+00:00" }
  },
  "message": "Post retrieved successfully",
  "code": 200
}
```

---

#### POST `/posts`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Form Data (multipart/form-data):**
- `post_title`: post text
- `post_visibility`: `true` or `false`
- `post_tags`: JSON list of tags
- `post_replying_to`: JSON list of usernames
- `age_rating`: `pg13` or `NSFW`
- `files`: image/video file
- `is_reply` optional query param: `true`/`false`
- `parent_post_id` optional query param: used for replies

**Validation in current handler:**
- If `is_reply=true`, `parent_post_id` is required.
- Must send text or file.
- `post_replying_to` must be a JSON array of usernames.
- File type must be in allowed post MIME list.
- File size must be under configured limits.

**Success Response (201):**

```json
{
  "data": {},
  "message": "post upload successfully",
  "code": 201
}
```

---

#### POST `/posts/<int:post_id>/repost`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Success Response (201):**

```json
{
  "data": {"is_reposted": true},
  "message": "Post reposted successfully",
  "code": 201
}
```

---

#### DELETE `/posts/<int:post_id>/repost`

**Success Response (201):**

```json
{
  "data": {"is_reposted": false},
  "message": "Post repost removed successfully",
  "code": 201
}
```

---

#### POST `/posts/<int:post_id>/like`

**Success Response (201):**

```json
{
  "data": {"is_liked": true},
  "message": "Post liked successfully",
  "code": 201
}
```

---

#### DELETE `/posts/<int:post_id>/like`

**Success Response (201):**

```json
{
  "data": {"is_liked": false},
  "message": "Post like removed successfully",
  "code": 201
}
```

---

#### POST `/posts/<int:post_id>/bookmark`

**Success Response (201):**

```json
{
  "data": {"is_bookmarked": true},
  "message": "Post bookmarked successfully",
  "code": 201
}
```

---

#### DELETE `/posts/<int:post_id>/bookmark`

**Success Response (201):**

```json
{
  "data": {"is_bookmarked": false},
  "message": "Post bookmark removed successfully",
  "code": 201
}
```

---

#### POST `/posts/<int:post_id>/template`

**Success Response (200):**

```json
{
  "data": {"is_template": true},
  "message": "Post marked as template",
  "code": 200
}
```

---

#### DELETE `/posts/<int:post_id>/template`

**Success Response (200):**

```json
{
  "data": {"is_template": false},
  "message": "Post unmarked as template",
  "code": 200
}
```

---

#### GET `/posts/<int:post_id>/liked-users`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Query Params:**
- `limit` (default: 10, max 20)
- `offset` (default: 0)

**Success Response (200):**

```json
{
  "data": [
    {
      "user_id": 789,
      "username": "liker1",
      "name": "Liker One",
      "profile_img_url": "https://...",
      "is_following": false
    }
  ],
  "message": "Fetched data",
  "code": 200
}
```

---

#### GET `/posts/<int:post_id>/bookmarked-users`

Same shape as liked-users.

---

#### GET `/posts/<int:post_id>/reposted-users`

Same shape as liked-users.

---

#### GET `/posts/<int:post_id>/qouted-users`

This route is present in the current route registry and follows the same pattern as the liked/reposted list endpoints.

---

#### DELETE `/posts/<int:post_id>`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Success Response (201):**

```json
{
  "data": {},
  "message": "Post deleted successfully",
  "code": 201
}
```

---

#### PATCH `/posts/<int:post_id>`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Request Body:**

```json
{
  "title": "Updated title",
  "tags": ["tag1", "tag2"],
  "age_rating": "NSFW",
  "category": 2,
  "visibility": false
}
```

**Success Response (200):**

```json
{
  "data": {},
  "message": "Post updated successfully",
  "code": 200
}
```

---

#### GET `/posts/<int:post_id>/replies`

**Query Params:**
- `limit` (default: 10)
- `offset` (default: 0)

**Success Response (200):**
Returns a standard paginated list of reply posts.

---

#### POST `/posts/<int:post_id>/report`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Request Body:**

```json
{
  "reason": "Inappropriate content"
}
```

**Success Response (201):**

```json
{
  "data": {},
  "message": "Post reported successfully",
  "code": 201
}
```

---

### Collections

#### GET `/collections/list/<int:user_id>`

**Success Response (200):**

```json
{
  "data": [
    {
      "id": 1,
      "name": "My Memes",
      "description": "Collection of funny memes",
      "owner": 123,
      "created_at": "2024-01-01T00:00:00+00:00"
    }
  ],
  "message": "Fetched data",
  "code": 200
}
```

---

#### GET `/collections/<int:collection_id>`

Defined in the route config, but the current collection blueprint does not yet expose a concrete handler. Treat as a planned route until the backend implements it.

---

#### POST `/collections`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Request Body:**

```json
{
  "name": "My Memes",
  "description": "Collection of funny memes"
}
```

**Success Response (201):**

```json
{
  "message": "Collection created successfully",
  "code": 201
}
```

---

#### PATCH `/collections/<int:collection_id>`

Defined in the route config but currently not implemented in the active collection blueprint.

---

#### DELETE `/collections/<int:collection_id>`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Success Response (200):**

```json
{
  "data": {},
  "message": "Collection deleted successfully",
  "code": 200
}
```

---

#### POST `/collections/<int:collection_id>/<int:post_id>`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Success Response (201):**

```json
{
  "data": {},
  "message": "Post added to collection successfully",
  "code": 201
}
```

---

#### DELETE `/collections/<int:collection_id>/<int:post_id>`

**Success Response (200):**

```json
{
  "data": {},
  "message": "Post removed from collection successfully",
  "code": 200
}
```

---

### Notifications

#### GET `/notifications`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Query Params:**
- `mention` (default: `false`)
- `limit` (default: 15)
- `offset` (default: 0)

**Success Response (200):**

```json
{
  "data": [
    {
      "id": 1,
      "type": "like",
      "notice": {"post_id": 123, "by_user_id": 456},
      "created_at": "2024-01-01T00:00:00+00:00",
      "updated_at": "2024-01-01T00:00:00+00:00",
      "read_at": null
    }
  ],
  "message": "Notification fetched successfully",
  "code": 200
}
```

---

#### GET `/notifications/unread-count`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Success Response (200):**

```json
{
  "data": {"count": 5},
  "code": 200
}
```

---

#### PATCH `/notifications/<int:notification_id>/clicked`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Success Response (200):**

```json
{
  "data": {},
  "code": 200
}
```

---

### Search

#### GET `/search`

**Headers:**

```text
Authorization: Bearer <access_token>
```

**Query Params:**
- `q`: search query
- `filter_by` (default: `all`): `people`, `post`, or `all`
- `limit` (default: 10, max 10)
- `offset` (default: 0, max 10)

**Success Response (200):**

```json
{
  "data": [
    {
      "username": "johndoe",
      "name": "John Doe",
      "profile_img_url": "https://...",
      "is_following": false
    }
  ],
  "code": 200
}
```

---

#### GET `/search/suggestion?q=`

**Success Response (200):**

```json
{
  "data": [
    {
      "username": "johndoe",
      "name": "John Doe",
      "profile_img_url": "https://..."
    }
  ],
  "message": "Fetch data successfully",
  "code": 200
}
```

---

#### GET `/trending`

**Success Response (200):**

```json
{
  "data": [
    {"word": "#funny", "occur": 150},
    {"word": "#meme", "occur": 120}
  ],
  "message": "Fetch data successfully",
  "code": 200
}
```

---

#### GET `/trending/<string:hash_tag>/post`

**Query Params:**
- `limit` (default: 10)
- `offset` (default: 0)

**Success Response (200):**
Array of posts matching the hashtag.

---

### Media Assets

#### GET `/get_post_media/<int:post_id>`

Returns the media file as an attachment.

---

#### GET `/get_profile_image/<string:username>`

**Success Response (200):**

```json
{
  "profile_img": "https://vps.memer.in/user_profile/<filename>"
}
```

---

#### GET `/user_profile/<path:filename>`

Returns a stored profile image. If the file does not exist, the backend falls back to the default profile image.

---

#### GET `/post_media/<path:filename>`

Returns a stored post media file. If the file does not exist, the backend falls back to the default media asset.

---

## Data Models

### Post Model

```json
{
  "user": {
    "user_id": 456,
    "username": "author",
    "name": "Author Name",
    "profile_img_url": "https://..."
  },
  "post": {
    "post_id": 123,
    "text": "Meme caption",
    "tags": ["tag1", "tag2"],
    "replying_to": ["user1", "user2"],
    "file_type": "image",
    "file_extension": "jpg",
    "visibility": true,
    "parent_post_id": null,
    "created_at": "2024-01-01T00:00:00+00:00",
    "age_rating": "pg13",
    "category": 1,
    "is_template": false,
    "is_deleted": false,
    "post_media_url": "https://...",
    "like_count": 10,
    "repost_count": 2,
    "bookmark_count": 5,
    "replies_count": 3,
    "is_liked": false,
    "is_bookmarked": false,
    "is_reposted": false
  }
}
```

The post-detail endpoint returns the same `user` and `post` objects under `data` instead of a list item.

### User Model

```json
{
  "user_id": 123,
  "name": "John Doe",
  "username": "johndoe",
  "email": "john@example.com",
  "join_date": "2024-01-01T00:00:00+00:00",
  "role": 3,
  "account_status": "active",
  "bio": "Meme creator",
  "country": "India",
  "profile_img_url": "https://...",
  "follower_count": 100,
  "following_count": 50,
  "is_following": false
}
```

---

## Error Types

| Code | Error | Description |
|---|---|---|
| 400 | BadRequestError | Invalid request |
| 401 | UnAuthorizedError / InvalidCredentialsError / TokenExpiredError | Authentication issues |
| 403 | ForbiddenError | Access denied (banned, suspended, private content) |
| 404 | ResourceNotFoundError | Resource not found |
| 409 | ConflictError | Resource already exists |
| 429 | RateLimitExceededError | Too many requests |
| 500 | InternalServerError | Server error |
