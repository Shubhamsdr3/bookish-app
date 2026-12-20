import 'package:bookish/data/feed_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FeedData.fromJson reads createdAt from the feed item', () {
    final feedData = FeedData.fromJson({
      'createdAt': 1700000000000,
      'isLiked': false,
      'reader': {'userId': 'user-1', 'userName': 'shimona'},
      'post': {
        'postId': 'post-1',
        'caption': 'A book note',
        'bookName': 'Dune',
        'images': <String>[],
      },
      'like': {'count': 0, 'userIds': <String>[]},
      'comment': {'count': 0, 'userIds': <String>[]},
      'share': {'count': 0, 'userIds': <String>[]},
    });

    expect(feedData.createdAt, '1700000000000');
  });
}
