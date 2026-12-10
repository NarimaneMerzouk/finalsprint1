import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/cubits/avis_cubit.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/l10n/app_localizations.dart';

class LeaveReviewPage extends StatefulWidget {
  final String missionId;
  final String demandeurId;
  final String prestataireId;
  final String providerName;
  final String? providerPhotoUrl;
  final String providerJob;
  final String serviceTitle;
  final String closedLabel;
  final String amountLabel;
  final String? userPhotoUrl;

  const LeaveReviewPage({
    super.key,
    required this.missionId,
    required this.demandeurId,
    required this.prestataireId,
    required this.providerName,
    this.providerPhotoUrl,
    this.providerJob = '',
    this.serviceTitle = '',
    this.closedLabel = '',
    this.amountLabel = '',
    this.userPhotoUrl,
  });

  @override
  State<LeaveReviewPage> createState() => _LeaveReviewPageState();
}

class _LeaveReviewPageState extends State<LeaveReviewPage> {
  static const int _maxChars = 400;

  final _comment = TextEditingController();
  int _rating = 0;
  bool _loading = false;

  String _ratingLabel(AppLocalizations t, int rating) {
    switch (rating) {
      case 1:
        return t.ratingVeryDisappointing;
      case 2:
        return t.ratingDisappointing;
      case 3:
        return t.ratingFair;
      case 4:
        return t.ratingVeryGood;
      case 5:
        return t.ratingExcellent;
      default:
        return '';
    }
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context)!;
    if (_rating == 0) {
      _snack(t.selectRatingError, error: true);
      return;
    }
    if (_comment.text.trim().isEmpty) {
      _snack(t.requiredField, error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      final posted = await context.read<AvisCubit>().postAvis(
            missionId: widget.missionId,
            demandeurId: widget.demandeurId,
            prestataireId: widget.prestataireId,
            note: _rating,
            commentaire: _comment.text.trim(),
          );
      if (!mounted) return;
      if (!posted) {
        final state = context.read<AvisCubit>().state;
        _snack(
          state is AvisError ? state.message : 'La publication de l’avis a échoué.',
          error: true,
        );
        return;
      }
      _snack(t.reviewPublishedSuccess);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        _snack(e.toString().replaceFirst('Exception: ', ''), error: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? Colors.red.shade600 : styling.green,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: styling.cardSurface,
      appBar: _buildAppBar(t),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 28),
        child: Column(
          children: [
            _missionCard(t),
            const SizedBox(height: 14),
            _ratingCard(t),
            const SizedBox(height: 14),
            _experienceCard(t),
            const SizedBox(height: 14),
            _privacyNote(t),
            const SizedBox(height: 18),
            _publishButton(t),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(AppLocalizations t) {
    return AppBar(
      backgroundColor: styling.cardSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: styling.text_primary),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      titleSpacing: 0,
      title: Text(
        t.leaveReviewTitle,
        style: styling.title_medium.copyWith(fontSize: 17),
      ),
      actions: [
        if (widget.userPhotoUrl != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: styling.border,
              backgroundImage: NetworkImage(widget.userPhotoUrl!),
            ),
          ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: styling.background_white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: styling.border.withValues(alpha: 0.7)),
      ),
      child: child,
    );
  }

  // ---- 1. Mission summary ----
  Widget _missionCard(AppLocalizations t) {
    return _card(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: widget.providerPhotoUrl == null
                    ? Container(
                        width: 54,
                        height: 54,
                        color: styling.border,
                        child: const Icon(
                          Icons.person,
                          color: styling.text_secondary,
                        ),
                      )
                    : Image.network(
                  widget.providerPhotoUrl!,
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 54,
                    height: 54,
                    color: styling.border,
                    child:
                        const Icon(Icons.person, color: styling.text_secondary),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.providerName,
                            style: styling.title_medium.copyWith(fontSize: 16),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: styling.green_background
                                .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            t.missionCompleted,
                            style: styling.caption_small.copyWith(
                              color: styling.text_on_mint,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.providerJob.isEmpty
                          ? widget.serviceTitle
                          : widget.providerJob,
                      style: styling.caption_small.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.servicePrefix(widget.serviceTitle),
                      style: styling.caption_small.copyWith(
                        color: styling.green,
                        fontWeight: FontWeight.w600,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: styling.cardSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.event_available_outlined,
                  size: 18,
                  color: styling.green,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.closedLabel,
                    style: styling.caption_small.copyWith(fontSize: 12),
                  ),
                ),
                Text(
                  t.amountPrefix,
                  style: styling.caption_small.copyWith(fontSize: 12),
                ),
                Text(
                  widget.amountLabel,
                  style: styling.orange_text.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ratingCard(AppLocalizations t) {
    return _card(
      child: Column(
        children: [
          Text(
            t.yourAppreciationUpper,
            style: styling.caption_small.copyWith(
              color: styling.green,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t.howWasMission,
            textAlign: TextAlign.center,
            style: styling.title_medium.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final filled = i < _rating;
              return GestureDetector(
                onTap: () => setState(() => _rating = i + 1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Icon(
                    filled ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 44,
                    color: styling.star_gold,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
            decoration: BoxDecoration(
              color: styling.cardSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _rating == 0
                  ? t.tapStarToRate
                  : '$_rating / 5 — ${_ratingLabel(t, _rating)}',
              style: styling.title_medium.copyWith(
                fontSize: 12.5,
                color:
                    _rating == 0 ? styling.text_secondary : styling.star_gold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _experienceCard(AppLocalizations t) {
    final firstName = widget.providerName.split(' ').first;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t.yourExperienceReview,
                style: styling.title_medium.copyWith(fontSize: 15),
              ),
              Text(
                '${_comment.text.length} / $_maxChars',
                style: styling.caption_small.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _comment,
            minLines: 4,
            maxLines: 6,
            maxLength: _maxChars,
            keyboardType: TextInputType.multiline,
            onChanged: (_) => setState(() {}),
            buildCounter: (_,
                    {required currentLength,
                    required isFocused,
                    required maxLength}) =>
                null,
            style: styling.title_medium.copyWith(fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: t.reviewCommentHint(firstName),
              hintStyle: styling.body_medium,
              filled: true,
              fillColor: styling.cardSurface,
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: styling.orange),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _privacyNote(AppLocalizations t) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(
            Icons.verified_user_outlined,
            size: 18,
            color: styling.green,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            t.reviewPrivacyNotice,
            style: styling.caption_small.copyWith(fontSize: 11.5),
          ),
        ),
      ],
    );
  }

  Widget _publishButton(AppLocalizations t) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _loading ? null : _submit,
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) {
              return styling.orange.withValues(alpha: 0.6);
            }
            if (s.contains(WidgetState.pressed) ||
                s.contains(WidgetState.hovered)) {
              return styling.orange_hover;
            }
            return styling.orange;
          }),
        ),
        child: _loading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: styling.text_on_button,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.send_outlined,
                    color: styling.text_on_button,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    t.publishReviewButton,
                    style: styling.button_text.copyWith(fontSize: 15),
                  ),
                ],
              ),
      ),
    );
  }
}
