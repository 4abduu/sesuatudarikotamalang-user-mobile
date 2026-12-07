import 'package:flutter/material.dart';
import '../../../shared/app_scaffold.dart';
import 'widgets/pickup_card.dart';
import 'widgets/category_chip_row.dart';
import 'widgets/recommendation_section.dart';
import 'widgets/story_highlight_section.dart';
import 'widgets/creators_preview_section.dart';
import 'widgets/review_summary_section.dart';
import 'widgets/become_creator_cta_banner.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ritme jarak: 12 / 16 / 24 / 28. Rak geser (rekomendasi, kreator) dan
    // kartu cerita mengatur padding horizontalnya sendiri, supaya rak bisa
    // digeser sampai tepi layar dan kartu cerita tidak meninggalkan celah
    // kosong saat disembunyikan.
    return const AppScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: PickupCard(),
            ),
            Padding(
              padding: EdgeInsets.only(top: 12),
              child: CategoryChipRow(),
            ),
            Padding(
              padding: EdgeInsets.only(top: 24),
              child: RecommendationSection(),
            ),
            StoryHighlightSection(),
            Padding(
              padding: EdgeInsets.only(top: 24),
              child: CreatorsPreviewSection(),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 28, 16, 0),
              child: ReviewSummarySection(),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 28, 16, 24),
              child: BecomeCreatorCtaBanner(),
            ),
          ],
        ),
      ),
    );
  }
}
