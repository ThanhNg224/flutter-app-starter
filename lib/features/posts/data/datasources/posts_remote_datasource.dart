import 'package:dio/dio.dart';
import 'package:flutter_core_base/app/network/app_dio_client.dart';
import 'package:flutter_core_base/core/config/app_config_controller.dart';
import 'package:flutter_core_base/core/constants/api_endpoints.dart';
import 'package:flutter_core_base/core/constants/app_constants.dart';
import 'package:flutter_core_base/core/errors/app_exception.dart';
import 'package:flutter_core_base/features/posts/data/models/post_dto.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'posts_remote_datasource.g.dart';

abstract interface class IPostsRemoteDataSource {
  Future<List<PostDto>> getPosts({int page = 1, int limit = 10});
  Future<PostDto> getPostDetail(int id);
  Future<PostDto> createPost({required String title, required String body, int userId = 1});
  Future<void> deletePost(int id);
}

class PostsRemoteDataSource implements IPostsRemoteDataSource {
  final Dio dio;

  const PostsRemoteDataSource({required this.dio});

  @override
  Future<List<PostDto>> getPosts({int page = 1, int limit = 10}) async {
    final response = await dio.get<List<dynamic>>(
      ApiEndpoints.posts,
      queryParameters: {'_page': page, '_limit': limit},
    );

    final rawList = response.data ?? [];
    return rawList.map((e) => PostDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<PostDto> getPostDetail(int id) async {
    final response = await dio.get<Map<String, dynamic>>('${ApiEndpoints.posts}/$id');
    return PostDto.fromJson(response.data!);
  }

  @override
  Future<PostDto> createPost({required String title, required String body, int userId = 1}) async {
    final response = await dio.post<Map<String, dynamic>>(
      ApiEndpoints.posts,
      data: {'title': title, 'body': body, 'userId': userId},
    );
    return PostDto.fromJson(response.data!);
  }

  @override
  Future<void> deletePost(int id) async {
    await dio.delete<dynamic>('${ApiEndpoints.posts}/$id');
  }
}

/// A finite, in-memory demo feed. Mutations survive navigation and refresh for
/// the lifetime of this data source, but are never written to disk or sent.
class MockPostsRemoteDataSource implements IPostsRemoteDataSource {
  MockPostsRemoteDataSource({this.delay = AppConstants.mockSdkDelay});

  final Duration delay;
  static const _seedCount = 23;
  int _nextId = _seedCount + 1;
  final List<PostDto> _posts = List.generate(_seedCount, (index) {
    final id = index + 1;
    return PostDto(
      id: id,
      title: 'Sample Article #$id: Clean Architecture & Riverpod',
      body: 'A sample article demonstrating Riverpod and Clean Architecture.',
      userId: (index % 3) + 1,
      tags: const ['General', 'Article'],
      createdAt: DateTime.utc(2025, 1, 1).subtract(Duration(hours: id)),
    );
  });

  @override
  Future<List<PostDto>> getPosts({int page = 1, int limit = 10}) async {
    await Future<void>.delayed(delay);
    return _posts.skip((page - 1) * limit).take(limit).toList(growable: false);
  }

  @override
  Future<PostDto> getPostDetail(int id) async {
    await Future<void>.delayed(delay);
    return _posts.firstWhere(
      (post) => post.id == id,
      orElse: () => throw const ServerException(message: 'Demo post not found', statusCode: 404),
    );
  }

  @override
  Future<PostDto> createPost({required String title, required String body, int userId = 1}) async {
    await Future<void>.delayed(delay);
    final post = PostDto(
      id: _nextId++,
      title: title,
      body: body,
      userId: userId,
      tags: const ['General', 'Article'],
      createdAt: DateTime.now(),
    );
    _posts.insert(0, post);
    return post;
  }

  @override
  Future<void> deletePost(int id) async {
    await Future<void>.delayed(delay);
    _posts.removeWhere((post) => post.id == id);
  }
}

@Riverpod(keepAlive: true)
Future<IPostsRemoteDataSource> postsRemoteDataSource(Ref ref) async {
  final config = await ref.watch(appConfigControllerProvider.future);
  if (config.mockSdkEnabled) return MockPostsRemoteDataSource();
  return PostsRemoteDataSource(dio: await ref.watch(dioClientProvider.future));
}
