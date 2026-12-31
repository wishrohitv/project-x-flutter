import 'package:flutter_test/flutter_test.dart';
import 'package:memer_in/core/shared/model/post_model.dart';
import 'package:memer_in/core/shared/model/user_model.dart';
import 'package:memer_in/core/shared/model/user_summary.dart';

/// A post exactly as the backend's `_query_posts` returns it.
Map<String, dynamic> backendPost() => {
  'user': {
    'profile_img_url': 'http://h/api/v1/user_profile/default',
    'username': 'a',
    'name': 'A',
    'user_id': 1,
  },
  'post': {
    'post_id': 5,
    'text': 'hi #x',
    'tags': '["x"]',
    'replying_to': ['b'],
    'file_type': null,
    'file_extension': null,
    'visibility': true,
    'parent_post': 3,
    'created_at': '2026-12-01T10:00:00.123456+00:00',
    'age_rating': 'NSFW',
    'category': 1,
    'is_template': false,
    'post_media_url': 'http://h/api/v1/post_media/null',
    'like_count': 2,
    'repost_count': 0,
    'quote_count': 6,
    'bookmark_count': 1,
    'replies_count': 4,
    'is_liked': true,
    'is_bookmarked': false,
    'is_reposted': false,
  },
};

void main() {
  group('PostModel.fromMap', () {
    test('reads the backend shape', () {
      final post = PostModel.fromMap(backendPost());

      expect(post.postId, 5);
      expect(post.author.userId, 1);
      expect(post.author.username, 'a');
      expect(post.author.name, 'A');
      expect(post.author.profileImgUrl, 'http://h/api/v1/user_profile/default');
      expect(post.text, 'hi #x');
      expect(post.hasText, isTrue);
      expect(post.replyingTo, ['b']);
      expect(post.isReply, isTrue);
      expect(post.isPublic, isTrue);
      expect(post.category, 1);
      expect(post.isTemplate, isFalse);
      expect(post.likeCount, 2);
      expect(post.repostCount, 0);
      expect(post.quoteCount, 6);
      expect(post.bookmarkCount, 1);
      expect(post.repliesCount, 4);
      expect(post.isLiked, isTrue);
      expect(post.isBookmarked, isFalse);
      expect(post.isReposted, isFalse);
    });

    test('has no media URL when file_type is null', () {
      final post = PostModel.fromMap(backendPost());

      expect(post.mediaUrl, isNull);
      expect(post.fileType, isNull);
      expect(post.hasMedia, isFalse);
    });

    test('keeps the media URL of image and video posts', () {
      final map = backendPost();
      map['post']
        ..['file_type'] = 'video'
        ..['file_extension'] = 'mp4'
        ..['post_media_url'] = 'http://h/api/v1/post_media/abc.mp4';

      final post = PostModel.fromMap(map);

      expect(post.mediaUrl, 'http://h/api/v1/post_media/abc.mp4');
      expect(post.hasMedia, isTrue);
      expect(post.isVideo, isTrue);
      expect(post.fileExtension, 'mp4');
    });

    test('parent_post is the quoted post id', () {
      expect(PostModel.fromMap(backendPost()).quotedPostId, 3);

      final reply = backendPost();
      reply['post']['parent_post'] = null;
      expect(PostModel.fromMap(reply).quotedPostId, isNull);
    });

    test('tags parse from a JSON-encoded string', () {
      expect(PostModel.fromMap(backendPost()).tags, ['x']);
    });

    test('NSFW age rating', () {
      final post = PostModel.fromMap(backendPost());
      expect(post.ageRating, 'NSFW');
      expect(post.isNsfw, isTrue);

      final safe = backendPost();
      safe['post']['age_rating'] = 'pg13';
      expect(PostModel.fromMap(safe).isNsfw, isFalse);
    });

    test('createdAt is converted to local time', () {
      final post = PostModel.fromMap(backendPost());

      expect(post.createdAt.isUtc, isFalse);
      expect(
        post.createdAt.isAtSameMomentAs(
          DateTime.utc(2026, 12, 1, 10, 0, 0, 123, 456),
        ),
        isTrue,
      );
    });

    test('toMap and fromMap round-trip', () {
      final post = PostModel.fromMap(backendPost());

      expect(PostModel.fromMap(post.toMap()), post);
      expect(PostModel.fromJson(post.toJson()), post);
    });

    test('round-trips a post with media', () {
      final map = backendPost();
      map['post']
        ..['file_type'] = 'image'
        ..['file_extension'] = 'png'
        ..['post_media_url'] = 'http://h/api/v1/post_media/abc.png';
      final post = PostModel.fromMap(map);

      expect(PostModel.fromMap(post.toMap()), post);
    });

    test('accepts wrong types without throwing', () {
      final post = PostModel.fromMap({
        'user': {'user_id': '7', 'username': 42, 'name': ''},
        'post': {
          'post_id': '5',
          'text': 123,
          'tags': 'cats, dogs ,',
          'replying_to': null,
          'visibility': 'false',
          'parent_post': {'post_id': 3},
          'created_at': 'not a date',
          'category': 2.0,
          'is_template': 1,
          'like_count': '12',
          'repost_count': 3.7,
          'bookmark_count': null,
          'replies_count': 'many',
          'is_liked': 'true',
          'is_bookmarked': 0,
          'is_reposted': 'yes',
        },
      });

      expect(post.postId, 5);
      expect(post.author.userId, 7);
      expect(post.author.username, '42');
      expect(post.author.name, isNull);
      expect(post.text, '123');
      expect(post.tags, ['cats', 'dogs']);
      expect(post.replyingTo, isEmpty);
      expect(post.isPublic, isFalse);
      expect(post.quotedPostId, isNull);
      expect(post.createdAt, DateTime.fromMillisecondsSinceEpoch(0));
      expect(post.category, 2);
      expect(post.isTemplate, isTrue);
      expect(post.likeCount, 12);
      expect(post.repostCount, 3);
      expect(post.bookmarkCount, 0);
      expect(post.repliesCount, 0);
      expect(post.isLiked, isTrue);
      expect(post.isBookmarked, isFalse);
      expect(post.isReposted, isFalse);
      expect(post.ageRating, 'pg13');
    });

    test('reads a flat post and a list of tags', () {
      final post = PostModel.fromMap({
        'id': 8,
        'text': '',
        'tags': ['a', 1],
        'created_at': '2026-12-01 10:00:00+00:00',
      });

      expect(post.postId, 8);
      expect(post.text, isNull);
      expect(post.hasText, isFalse);
      expect(post.quoteCount, 0);
      expect(post.tags, ['a', '1']);
      expect(post.author.username, '');
      expect(
        post.createdAt.isAtSameMomentAs(DateTime.utc(2026, 12, 1, 10)),
        isTrue,
      );
    });

    test('broken JSON tags fall back to splitting on commas', () {
      final map = backendPost();
      map['post']['tags'] = '[cats, dogs';

      expect(PostModel.fromMap(map).tags, ['[cats', 'dogs']);
    });
  });

  group('UserModel.fromMap', () {
    Map<String, dynamic> profile() => {
      'user_id': 3,
      'name': 'Bob',
      'username': 'bob',
      'email': '',
      'join_date': '2026-01-02T03:04:05+00:00',
      'role': 'user',
      'account_status': 'active',
      'bio': 'I post memes',
      'country': 'India',
      'profile_img_url': 'http://h/api/v1/user_profile/default',
      'follower_count': 10,
      'following_count': 2,
      'is_following': true,
    };

    test('reads a profile with role as a string and no post_count', () {
      final user = UserModel.fromMap(profile());

      expect(user.userId, 3);
      expect(user.username, 'bob');
      expect(user.displayName, 'Bob');
      expect(user.email, '');
      expect(user.role, 'user');
      expect(user.accountStatus, 'active');
      expect(user.bio, 'I post memes');
      expect(user.country, 'India');
      expect(user.followerCount, 10);
      expect(user.followingCount, 2);
      expect(user.postCount, 0);
      expect(user.isFollowing, isTrue);
      expect(user.joinDate.isUtc, isFalse);
      expect(
        user.joinDate.isAtSameMomentAs(DateTime.utc(2026, 1, 2, 3, 4, 5)),
        isTrue,
      );
    });

    test('reads the signup response (id, numeric role)', () {
      final user = UserModel.fromMap({
        'id': 12,
        'name': null,
        'username': 'carol',
        'email': 'carol@example.com',
        'join_date': '2026-01-02T03:04:05.000001+00:00',
        'role': 3,
        'account_status': 'active',
      });

      expect(user.userId, 12);
      expect(user.role, '3');
      expect(user.name, isNull);
      expect(user.displayName, 'carol');
      expect(user.email, 'carol@example.com');
      expect(user.bio, isNull);
    });

    test('defaults missing fields', () {
      final user = UserModel.fromMap(const {'username': 'x'});

      expect(user.userId, 0);
      expect(user.accountStatus, 'active');
      expect(user.profileImgUrl, '');
      expect(user.joinDate, DateTime.fromMillisecondsSinceEpoch(0));
    });

    test('toMap and fromMap round-trip', () {
      final user = UserModel.fromMap({...profile(), 'post_count': 7});

      expect(UserModel.fromMap(user.toMap()), user);
    });

    test('toSummary keeps the public fields', () {
      final summary = UserModel.fromMap(profile()).toSummary();

      expect(
        summary,
        const UserSummary(
          userId: 3,
          username: 'bob',
          name: 'Bob',
          profileImgUrl: 'http://h/api/v1/user_profile/default',
          isFollowing: true,
        ),
      );
    });
  });

  group('UserSummary', () {
    test('reads a search or follower list entry', () {
      final user = UserSummary.fromMap({
        'user_id': 4,
        'username': 'dave',
        'name': ' ',
        'profile_img_url': 'http://h/api/v1/user_profile/x.png',
        'file_extension': 'png',
        'file_type': 'image',
        'is_following': false,
      });

      expect(user.userId, 4);
      expect(user.username, 'dave');
      expect(user.displayName, 'dave');
      expect(user.isFollowing, isFalse);
    });

    test('user id may be missing or sent as id', () {
      expect(UserSummary.fromMap(const {'username': 'e'}).userId, isNull);
      expect(UserSummary.fromMap(const {'id': '9', 'username': 'e'}).userId, 9);
    });

    test('copyWith changes only isFollowing', () {
      const user = UserSummary(userId: 1, username: 'f', name: 'F');

      final followed = user.copyWith(isFollowing: true);

      expect(followed.isFollowing, isTrue);
      expect(followed.copyWith(isFollowing: false), user);
    });

    test('toMap and fromMap round-trip', () {
      const user = UserSummary(
        userId: 1,
        username: 'f',
        name: 'F',
        profileImgUrl: 'u',
        isFollowing: true,
      );

      expect(UserSummary.fromMap(user.toMap()), user);
    });
  });
}
