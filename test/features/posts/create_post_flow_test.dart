import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_core_base/core/errors/failure.dart';
import 'package:flutter_core_base/core/widgets/app_bottom_sheet.dart';
import 'package:flutter_core_base/core/widgets/app_text_field.dart';
import 'package:flutter_core_base/features/posts/domain/entities/post.dart';
import 'package:flutter_core_base/features/posts/presentation/widgets/create_post_bottom_sheet.dart';
import 'package:flutter_core_base/l10n/app_localizations_vi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../support/widget_harness.dart';

void main() {
  testWidgets('VI draft at 320dp and 200% text survives IME, failure, and retry', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final l10n = AppLocalizationsVi();
    final requests = <Completer<Either<Failure, Post>>>[];
    bool? created;
    await tester.pumpWidget(
      harness(
        locale: const Locale('vi'),
        brightness: Brightness.dark,
        textScaler: TextScaler.linear(2),
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              created = await AppBottomSheet.show<bool>(
                context: context,
                title: l10n.createPostTitle,
                dismissible: false,
                builder: (_) => CreatePostBottomSheet(
                  onSubmit: ({required title, required body}) {
                    expect(title, 'Tiêu đề');
                    expect(body, 'Nội dung');
                    final reply = Completer<Either<Failure, Post>>();
                    requests.add(reply);
                    return reply.future;
                  },
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final fields = find.byType(AppTextField);
    final title = fields.at(0);
    final body = fields.at(1);
    final publish = find.text(l10n.publishPostButton);
    await tester.ensureVisible(title);
    await tester.enterText(title, 'Tiêu đề');
    await tester.ensureVisible(body);
    await tester.enterText(body, 'Nội dung');
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();

    await tester.ensureVisible(publish);
    await tester.tap(publish);
    await tester.pump();
    expect(requests, hasLength(1));
    expect(tester.takeException(), isNull);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(CreatePostBottomSheet), findsOneWidget);
    expect(requests, hasLength(1));

    requests.single.complete(const Left(Failure.network()));
    await tester.pumpAndSettle();
    expect(find.text(l10n.errorNetwork), findsOneWidget);
    expect(tester.widget<AppTextField>(title).controller!.text, 'Tiêu đề');
    expect(tester.widget<AppTextField>(body).controller!.text, 'Nội dung');
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(publish);
    await tester.tap(publish);
    await tester.pump();
    expect(requests, hasLength(2));
    requests.last.complete(const Right(Post(id: 1, title: 'Tiêu đề', body: 'Nội dung', userId: 1)));
    await tester.pumpAndSettle();
    expect(created, isTrue);
    expect(find.byType(CreatePostBottomSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
