import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'orders_page.dart';
import 'parts.dart';

class ReviewsPage extends ConsumerWidget {
  const ReviewsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    return AdminPage(
      title: texts.navReviews,
      children: [
        AsyncBody(
          ref.watch(starsProvider),
          onRetry: () => ref.invalidate(starsProvider),
          builder: (stars) {
            final count = stars.fold(0, (a, b) => a + b);
            if (count == 0) return const SizedBox();
            final sum = stars.indexed.fold(0, (a, s) => a + (s.$1 + 1) * s.$2);
            return BomboCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    texts.averageStars((sum / count).toStringAsFixed(1)),
                    style: BomboText.h1,
                  ),
                  for (var n = 5; n >= 1; n--)
                    Text('${texts.starsCount(n)}: ${stars[n - 1]}'),
                ],
              ),
            );
          },
        ),
        PagedView(
          reviewsAt,
          'reviews',
          empty: texts.noReviews,
          builder: (review) => BomboChoice(
            selected: false,
            onTap: () => open<void>(context, ManagedOrderPage(review.orderId)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  label: texts.starsCount(review.stars),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var n = 1; n <= 5; n++)
                        Icon(
                          n <= review.stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 22,
                          color: n <= review.stars
                              ? BomboColors.spongeDark
                              : BomboColors.inkSoft,
                        ),
                    ],
                  ),
                ),
                if (review.comment case final comment?) Text(comment),
                Text(
                  '${review.customer} · ${review.car} · ${dateOf(review.at)}',
                  style: muted,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
