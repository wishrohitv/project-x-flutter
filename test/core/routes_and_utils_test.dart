import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:memer_in/core/router/routes.dart';
import 'package:memer_in/core/shared/utils/format_date.dart';
import 'package:memer_in/core/shared/utils/text_entities.dart';
import 'package:memer_in/core/shared/utils/validators.dart';
import 'package:memer_in/features/domains/posts/data/post_repository.dart';

/// The path of a built location, as the router's redirect sees it.
String pathOf(String location) => Uri.parse(location).path;

Map<String, String> queryOf(String location) =>
    Uri.parse(location).queryParameters;

void main() {
  group('Routes.requiresLogin and isAuthScreen', () {
    // Every location a screen can navigate to, and whether a guest is sent
    // to the login screen for it.
    final locations = <String, bool>{
      Routes.splash: false,
      Routes.loginWith(from: '/post/5', username: 'bob'): false,
      Routes.signup: false,
      Routes.otpFor(userId: 3, username: 'bob', from: '/home'): false,
      Routes.forgotPassword: false,
      Routes.resetPasswordFor('bob@example.com'): false,
      Routes.home: false,
      Routes.search: false,
      Routes.notifications: true,
      Routes.collections: true,
      Routes.compose: true,
      Routes.composeWith(replyTo: 1): true,
      Routes.composeWith(quote: 2): true,
      Routes.composeWith(edit: 3): true,
      Routes.post(5): false,
      Routes.post(5, focusReply: true): false,
      Routes.postEngagement(5, 'likes'): true,
      Routes.postEngagement(5, 'reposts'): true,
      Routes.postEngagement(5, 'bookmarks'): true,
      Routes.postEngagement(5, 'quotes'): true,
      Routes.media('http://h/api/v1/post_media/a.png'): false,
      Routes.profile('bob'): false,
      Routes.connections('bob', userId: 3): true,
      Routes.connections('bob', userId: 3, following: true): true,
      Routes.bookmarks: true,
      Routes.likedPosts: true,
      Routes.myTemplates: true,
      Routes.collection(7): true,
      Routes.searchResults('cats'): true,
      Routes.hashtag('cats'): false,
      Routes.settings: false,
      Routes.editProfile: true,
      Routes.blockedAccounts: true,
    };

    const authScreens = {
      Routes.login,
      Routes.signup,
      Routes.otp,
      Routes.forgotPassword,
      Routes.resetPassword,
    };

    for (final entry in locations.entries) {
      final path = pathOf(entry.key);

      test('${entry.key} needs login: ${entry.value}', () {
        expect(Routes.requiresLogin(path), entry.value);
        expect(Routes.isAuthScreen(path), authScreens.contains(path));
      });
    }

    test('a username with a slash still matches the connections route', () {
      final location = Routes.connections('a/b', userId: 3);

      expect(Routes.requiresLogin(pathOf(location)), isTrue);
    });

    test('connections need login with or without the /profile prefix', () {
      expect(Routes.requiresLogin('/bob/followers'), isTrue);
      expect(Routes.requiresLogin('/bob/following'), isTrue);
      expect(Routes.requiresLogin('/profile/home/followers'), isTrue);
      expect(Routes.requiresLogin('/bob'), isFalse);
      expect(Routes.requiresLogin('/profile/home'), isFalse);
      expect(Routes.requiresLogin('/bob/other'), isFalse);
    });

    test('unknown engagement kinds are not private routes', () {
      expect(Routes.requiresLogin('/post/5/other'), isFalse);
      expect(Routes.requiresLogin('/collection/abc'), isFalse);
    });
  });

  group('Routes builders', () {
    test('loginWith encodes from and username', () {
      final location = Routes.loginWith(
        from: '/post/5?reply=1',
        username: 'bob',
      );

      expect(pathOf(location), Routes.login);
      expect(queryOf(location), {'from': '/post/5?reply=1', 'username': 'bob'});
      expect(location, isNot(contains('?reply')));
    });

    test('loginWith without arguments has no parameters', () {
      final location = Routes.loginWith();

      expect(pathOf(location), Routes.login);
      expect(queryOf(location), isEmpty);
    });

    test('otpFor keeps the user id, username and from', () {
      final location = Routes.otpFor(
        userId: 42,
        username: 'bob',
        from: '/home',
      );

      expect(pathOf(location), Routes.otp);
      expect(queryOf(location), {
        'userId': '42',
        'username': 'bob',
        'from': '/home',
      });
    });

    test('resetPasswordFor keeps a plus sign in an email address', () {
      final location = Routes.resetPasswordFor('a+b@example.com');

      expect(queryOf(location), {'user': 'a+b@example.com'});
    });

    test('post and compose locations', () {
      expect(Routes.post(5), '/post/5');
      expect(Routes.post(5, focusReply: true), '/post/5?reply=1');
      expect(Routes.postEngagement(5, 'quotes'), '/post/5/quotes');
      expect(Routes.composeWith(replyTo: 1), '/compose?reply=1');
      expect(Routes.composeWith(quote: 2), '/compose?quote=2');
      expect(Routes.composeWith(edit: 3), '/compose?edit=3');
    });

    test('media keeps the whole URL, query included', () {
      const url = 'http://h/api/v1/post_media/a b.png?x=1&y=2#frag';

      expect(queryOf(Routes.media(url)), {'url': url});
    });

    test('profiles live at the root and encode the username', () {
      expect(Routes.profile('bob'), '/bob');
      expect(Routes.profile('a b'), '/a%20b');
    });

    test('usernames that clash with an app path get the /profile prefix', () {
      expect(Routes.profile('home'), '/profile/home');
      expect(Routes.profile('Settings'), '/profile/Settings');
      expect(Routes.profile('profile'), '/profile/profile');
      expect(Routes.profile('homer'), '/homer');
    });

    test('hashtag encodes the path segment', () {
      expect(Routes.hashtag('#cats'), '/hashtag/cats');
      expect(Routes.hashtag('cats'), '/hashtag/cats');

      final unicode = Routes.hashtag('मीम');
      expect(unicode, isNot(contains('मीम')));
      expect(Uri.decodeComponent(unicode.split('/').last), 'मीम');
    });

    test('connections sit under the profile and carry the id', () {
      final location = Routes.connections('bob', userId: 3, following: true);

      expect(pathOf(location), '/bob/following');
      expect(queryOf(location), {'id': '3'});
      expect(Routes.connections('bob', userId: 3), '/bob/followers?id=3');
    });

    test('connections without an id have no query', () {
      expect(Routes.connections('bob'), '/bob/followers');
      expect(
        Routes.connections('home', following: true),
        '/profile/home/following',
      );
    });

    test('searchResults encodes # and &', () {
      final location = Routes.searchResults('cats #funny & dogs');

      expect(location, contains('%23'));
      expect(location, contains('%26'));
      expect(location, isNot(contains('#')));
      expect(queryOf(location), {'q': 'cats #funny & dogs'});
    });

    test('collection location', () {
      expect(Routes.collection(7), '/collection/7');
    });
  });

  group('Validators', () {
    test('required', () {
      expect(Validators.required(null, 'Name'), 'Name is required');
      expect(Validators.required('   ', 'Name'), 'Name is required');
      expect(Validators.required('x', 'Name'), isNull);
      expect(Validators.usernameOrEmail(''), 'Username or email is required');
    });

    test('username', () {
      expect(Validators.username(''), 'Username is required');
      expect(Validators.username('meme_lord_42'), isNull);
      expect(Validators.username('  padded  '), isNull);
      expect(
        Validators.username('has space'),
        'Use letters, numbers and underscores only',
      );
      expect(
        Validators.username('josé'),
        'Use letters, numbers and underscores only',
      );
      expect(Validators.username('a' * 40), isNull);
      expect(Validators.username('a' * 41), 'Use 40 characters or fewer');
    });

    test('email', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('me@example.com'), isNull);
      expect(Validators.email('not-an-email'), 'Enter a valid email address');
      expect(Validators.email('a@b'), 'Enter a valid email address');
      expect(
        Validators.email('${'a' * 30}@example.com'),
        'Use 40 characters or fewer',
      );
    });

    test('name is optional and at most 30 characters', () {
      expect(Validators.name(null), isNull);
      expect(Validators.name(''), isNull);
      expect(Validators.name('a' * 30), isNull);
      expect(Validators.name('a' * 31), 'Use 30 characters or fewer');
    });

    test('passwords', () {
      expect(Validators.loginPassword(''), 'Password is required');
      expect(Validators.loginPassword('x'), isNull);
      expect(Validators.newPassword(''), 'Password is required');
      expect(Validators.newPassword('short'), 'Use at least 8 characters');
      expect(Validators.newPassword('long enough!'), isNull);
      expect(
        Validators.newPassword('pässwörd123'),
        'Use letters, numbers and symbols found on a standard keyboard',
      );
      expect(Validators.confirmPassword('', 'abc'), 'Confirm your password');
      expect(Validators.confirmPassword('abd', 'abc'), "Passwords don't match");
      expect(Validators.confirmPassword('abc', 'abc'), isNull);
    });

    test('otp', () {
      expect(Validators.otp('123456'), isNull);
      expect(Validators.otp(' 123456 '), isNull);
      expect(Validators.otp('12345'), 'Enter the 6-digit code');
      expect(Validators.otp('1234567'), 'Enter the 6-digit code');
      expect(Validators.otp('12a456'), 'Enter the 6-digit code');
      expect(Validators.otp(null), 'Enter the 6-digit code');
    });

    test('maxLength', () {
      expect(Validators.maxLength('abc', 3), isNull);
      expect(Validators.maxLength('abcd', 3), 'Use 3 characters or fewer');
      expect(Validators.maxLength(null, 3), isNull);
    });
  });

  group('TextEntities', () {
    test('finds mentions but not email addresses', () {
      expect(
        TextEntities.mentions(
          'hi @bob and @alice_1, mail john@gmail.com or @bob again',
        ),
        ['bob', 'alice_1'],
      );
      expect(TextEntities.mentions('a.b@c.com'), isEmpty);
      expect(TextEntities.mentions('(@bob)'), ['bob']);
    });

    test('hashtags are unique, lowercased and need a word start', () {
      expect(TextEntities.hashtags('#Flutter is #fun #flutter'), [
        'flutter',
        'fun',
      ]);
      expect(TextEntities.hashtags('C# and abc#def'), isEmpty);
      expect(TextEntities.hashtags('#a#b'), ['a']);
      expect(TextEntities.hashtags('no tags here'), isEmpty);
    });

    test('hashtags may use any letters', () {
      expect(TextEntities.hashtags('#café #日本 #ñandú #ミーム #мем #2026'), [
        'café',
        '日本',
        'ñandú',
        'ミーム',
        'мем',
        '2026',
      ]);
    });

    test('hashtags in scripts with combining vowel signs stay whole', () {
      // मीम ("meme" in Hindi) is म + the vowel sign ी + म.
      expect(TextEntities.hashtags('#मीम #தமிழ்'), ['मीम', 'தமிழ்']);
    });

    test('pattern matches what the post text highlights', () {
      final matches = TextEntities.pattern
          .allMatches('@bob likes #cats')
          .map((match) => match.group(0))
          .toList();

      expect(matches, ['@bob', '#cats']);
    });

    test('truncate leaves short text alone', () {
      expect(TextEntities.truncate('short', 10), 'short');
      expect(TextEntities.truncate('exactly10!', 10), 'exactly10!');
    });

    test('truncate cuts at a word boundary when it can', () {
      const text = 'The quick brown fox jumps over the lazy dog';

      final cut = TextEntities.truncate(text, 22);

      expect(cut, 'The quick brown fox');
      expect(text.startsWith(cut), isTrue);
    });

    test('truncate cuts mid-word when there is no late space', () {
      const text = 'Supercalifragilisticexpialidocious words';

      expect(TextEntities.truncate(text, 10), 'Supercalif');
    });

    test('truncate never splits an emoji surrogate pair', () {
      final text = '${'a' * 9}😂😂😂';

      final cut = TextEntities.truncate(text, 10);

      expect(cut, '${'a' * 9}😂');
      expect(cut.runes.length, 10);
      expect(text.startsWith(cut), isTrue);
    });

    test('truncate keeps flags and joined emoji whole', () {
      // 🇮🇳 is two code points; 👨‍👩‍👧 is five joined by U+200D.
      expect(TextEntities.truncate('${'a' * 9}🇮🇳🇮🇳', 10), 'a' * 9);
      expect(TextEntities.truncate('${'a' * 8}👨‍👩‍👧 more', 10), 'a' * 8);
    });
  });

  group('formatPostTime', () {
    final now = DateTime(2026, 12, 1, 12);

    test('relative times for the last week', () {
      expect(formatPostTime(now, now: now), 'now');
      expect(
        formatPostTime(now.subtract(const Duration(seconds: 59)), now: now),
        'now',
      );
      expect(
        formatPostTime(now.add(const Duration(minutes: 5)), now: now),
        'now',
      );
      expect(
        formatPostTime(now.subtract(const Duration(minutes: 5)), now: now),
        '5m',
      );
      expect(
        formatPostTime(now.subtract(const Duration(hours: 3)), now: now),
        '3h',
      );
      expect(
        formatPostTime(now.subtract(const Duration(days: 6)), now: now),
        '6d',
      );
    });

    test('dates after a week', () {
      expect(formatPostTime(DateTime(2026, 11, 20, 9), now: now), '20 Nov');
      expect(formatPostTime(DateTime(2025, 3, 5), now: now), '5 Mar 2025');
    });
  });

  group('formatCount', () {
    test('compact counts', () {
      expect(formatCount(0), '0');
      expect(formatCount(999), '999');
      expect(formatCount(1000), '1K');
      expect(formatCount(1234), '1.2K');
      expect(formatCount(9999), '10K');
      expect(formatCount(15400), '15K');
      expect(formatCount(1000000), '1M');
      expect(formatCount(1250000), '1.3M');
      expect(formatCount(12000000), '12M');
    });

    test('just under a million rounds up to 1M', () {
      expect(formatCount(999499), '999K');
      expect(formatCount(999500), '1M');
      expect(formatCount(999999), '1M');
    });
  });

  group('PostRepository.encodeTags', () {
    test('no tags is null', () {
      expect(PostRepository.encodeTags(const []), isNull);
    });

    test('encodes a JSON list', () {
      expect(PostRepository.encodeTags(['cats', 'dogs']), '["cats","dogs"]');
    });

    test('drops tags that would pass the 100-character column', () {
      final tags = [for (var i = 0; i < 30; i++) 'hashtag$i'];

      final encoded = PostRepository.encodeTags(tags)!;
      final kept = (jsonDecode(encoded) as List).cast<String>();

      expect(encoded.length, lessThanOrEqualTo(PostRepository.maxTagsLength));
      expect(kept, tags.take(kept.length).toList());
      expect(
        jsonEncode([...kept, tags[kept.length]]).length,
        greaterThan(PostRepository.maxTagsLength),
      );
    });

    test('a single tag that is too long is dropped', () {
      expect(PostRepository.encodeTags(['x' * 99]), isNull);
      expect(PostRepository.encodeTags(['x' * 96]), '["${'x' * 96}"]');
    });

    test('non-ASCII tags stay under the limit too', () {
      final tags = [for (var i = 0; i < 20; i++) 'मीम$i'];

      final encoded = PostRepository.encodeTags(tags)!;

      expect(encoded.length, lessThanOrEqualTo(PostRepository.maxTagsLength));
      expect(
        encoded.runes.length,
        lessThanOrEqualTo(PostRepository.maxTagsLength),
      );
    });
  });
}
