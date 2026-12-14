import 'package:flutter_core_base/core/errors/app_exception.dart';
import 'package:flutter_core_base/features/posts/data/datasources/posts_remote_datasource.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the demo feed, detail and mutations use one finite in-memory store', () async {
    final demo = MockPostsRemoteDataSource(delay: Duration.zero);
    final first = await demo.getPosts();
    expect(first, hasLength(10));
    expect(await demo.getPostDetail(first.first.id), first.first);
    expect(await demo.getPosts(page: 3), hasLength(3));
    expect(await demo.getPosts(page: 4), isEmpty);

    final created = await demo.createPost(title: 'Draft', body: 'What I wrote');
    expect((await demo.getPosts()).first, created);
    expect(await demo.getPostDetail(created.id), created);

    await demo.deletePost(created.id);
    expect(await demo.getPosts(), first);
    await expectLater(demo.getPostDetail(created.id), throwsA(isA<ServerException>()));
  });
}
