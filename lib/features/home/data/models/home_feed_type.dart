/// The home feed tabs, in tab order.
enum HomeFeedType {
  /// Everyone's posts. Guests can see it.
  forYou,

  /// Posts from people the signed-in user follows. Needs an account.
  following,

  /// Posts marked as meme templates. Guests can see it.
  templates,
}
