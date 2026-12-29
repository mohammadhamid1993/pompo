import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'models.dart';
import 'parts.dart';

/// What only the manager can settle: lost passwords and disputed plates.
class RequestsPage extends ConsumerWidget {
  const RequestsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    return AdminPage(
      title: texts.navRequests,
      children: [
        Text(texts.passwordRequests, style: BomboText.h2),
        PagedView(
          recoveriesAt,
          'password-resets',
          empty: texts.noRequests,
          builder: _RecoveryCard.new,
        ),
        Text(texts.plateRequests, style: BomboText.h2),
        AsyncBody(
          ref.watch(claimsProvider),
          onRetry: () => ref.invalidate(claimsProvider),
          builder: (claims) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (claims.isEmpty)
                Text(texts.noRequests, textAlign: TextAlign.center),
              CardGrid(
                children: [for (final claim in claims) _ClaimCard(claim)],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecoveryCard extends ConsumerWidget {
  const _RecoveryCard(this.recovery);
  final Recovery recovery;

  Future<void> _makeCode(BuildContext context, WidgetRef ref) async {
    final code = await ref.read(apiProvider).recoveryCode(recovery.id);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _CodeDialog(recovery, code),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final until = recovery.codeExpiresAt;
    return BomboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(recovery.fullName, style: BomboText.h3),
          Text(localPhone(recovery.phone), textDirection: TextDirection.ltr),
          Text(
            '${dateOf(recovery.requestedAt)} ${clockOf(recovery.requestedAt)}',
            style: muted,
          ),
          if (until != null && until > nowSeconds)
            Tag(texts.codeSentUntil(clockOf(until))),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Doing(
                until == null ? texts.makeCode : texts.newCode,
                () => _makeCode(context, ref),
                icon: 'key',
                main: true,
              ),
              Doing(
                texts.dismiss,
                () => ref.read(apiProvider).dismissRecovery(recovery.id),
                danger: true,
                ask: texts.dismissAsk,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CodeDialog extends StatelessWidget {
  const _CodeDialog(this.recovery, this.code);
  final Recovery recovery;
  final String code;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return AlertDialog(
      title: Text(recovery.fullName, style: BomboText.h2),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          SelectableText(
            code,
            style: BomboText.h1.copyWith(letterSpacing: 4),
            textDirection: TextDirection.ltr,
          ),
          Text(texts.codeOnce),
        ],
      ),
      actions: [
        ActionButton(texts.back, onPressed: () => Navigator.of(context).pop()),
        ActionButton(
          texts.sendOnWhatsApp,
          icon: 'share',
          main: true,
          // In the customer's language, not the manager's.
          onPressed: () => openWhatsApp(
            context,
            lookupAppTexts(Locale(recovery.locale))
                .resetMessage(recovery.fullName, code),
            phone: recovery.phone,
          ),
        ),
      ],
    );
  }
}

class _ClaimCard extends ConsumerWidget {
  const _ClaimCard(this.claim);
  final PlateClaim claim;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context), api = ref.read(apiProvider);
    final PlateClaim(:claimed, :claimant, :linkedTo) = claim;
    Widget person(String text, Json person, Json car) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: BomboText.h3),
        Text(
          localPhone(person['phone'] as String),
          textDirection: TextDirection.ltr,
        ),
        Text('${car['make']} ${car['model']} · ${car['color']}', style: muted),
      ],
    );
    return BomboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(plateText('${claimed['plate']}'), style: BomboText.h2),
          person(
            texts.claimWants('${claimant['fullName']}'),
            claimant,
            claimed,
          ),
          person(texts.claimHas('${linkedTo['fullName']}'), linkedTo, linkedTo),
          Text(texts.claimNote),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Doing(
                texts.approve,
                () => api.decideClaim(claim.id, approve: true),
                main: true,
                ask: texts.claimNote,
              ),
              Doing(
                texts.reject,
                () => api.decideClaim(claim.id, approve: false),
                danger: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
