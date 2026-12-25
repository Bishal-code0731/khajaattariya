import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/s.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../../shared/widgets/loading_indicator.dart';

enum LegalDocument {
  terms('assets/legal/terms.txt'),
  privacy('assets/legal/privacy.txt');

  const LegalDocument(this.asset);
  final String asset;

  LegalDocument get other => this == terms ? privacy : terms;

  static LegalDocument fromSlug(String? slug) =>
      slug == 'privacy' ? LegalDocument.privacy : LegalDocument.terms;
}

sealed class LegalBlock {
  const LegalBlock(this.text);
  final String text;
}

class LegalTitle extends LegalBlock {
  const LegalTitle(super.text);
}

class LegalNotice extends LegalBlock {
  const LegalNotice(super.text);
}

class LegalHeading extends LegalBlock {
  const LegalHeading(super.text);
}

class LegalBullet extends LegalBlock {
  const LegalBullet(super.text);
}

class LegalParagraph extends LegalBlock {
  const LegalParagraph(super.text);
}

List<LegalBlock> parseLegalText(String raw) => [
      for (final line in raw.split('\n').map((l) => l.trimRight()))
        if (line.trim().isNotEmpty)
          if (line.startsWith('## '))
            LegalHeading(line.substring(3).trim())
          else if (line.startsWith('# '))
            LegalTitle(line.substring(2).trim())
          else if (line.startsWith('! '))
            LegalNotice(line.substring(2).trim())
          else if (line.startsWith('- '))
            LegalBullet(line.substring(2).trim())
          else
            LegalParagraph(line.trim()),
    ];

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    final p = context.palette;
    final text = context.text;
    return Scaffold(
      appBar: AppTopBar(
        title: document == LegalDocument.terms ? s.termsTitle : s.privacyTitle,
        actions: [
          TextButton(
            onPressed: () => context
                .pushReplacement('${RouteNames.legal}/${document.other.name}'),
            child: Text(document.other == LegalDocument.terms
                ? s.termsTitle
                : s.privacyTitle),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: FutureBuilder<String>(
        future: rootBundle.loadString(document.asset),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return AppErrorState(error: s.legalLoadFailed);
          }
          if (!snapshot.hasData) return const Center(child: AppLoader());
          final blocks = parseLegalText(snapshot.data!);
          final note = s.legalEnglishOnly;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
                    AppSpacing.lg, AppSpacing.screenHorizontal, AppSpacing.xxl),
                children: [
                  if (note.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text(note, style: text.caption),
                    ),
                  for (final b in blocks)
                    switch (b) {
                      LegalTitle() => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Semantics(
                              header: true,
                              child: Text(b.text, style: text.h2)),
                        ),
                      LegalNotice() => Container(
                          margin: const EdgeInsets.only(bottom: AppSpacing.md),
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: p.warningSoft,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: Text(b.text, style: text.label),
                        ),
                      LegalHeading() => Padding(
                          padding: const EdgeInsets.only(
                              top: AppSpacing.lg, bottom: AppSpacing.xs),
                          child: Semantics(
                              header: true,
                              child: Text(b.text, style: text.h3)),
                        ),
                      LegalBullet() => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                    top: 8, right: AppSpacing.sm),
                                child: Icon(Icons.circle,
                                    size: 6, color: p.textSecondary),
                              ),
                              Expanded(child: Text(b.text, style: text.body)),
                            ],
                          ),
                        ),
                      LegalParagraph() => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Text(b.text, style: text.body),
                        ),
                    },
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
