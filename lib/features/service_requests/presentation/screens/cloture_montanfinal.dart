import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/cubits/demandes_service_cubit.dart';
import 'package:mool_e_task/core/widgets/bottomBar.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/reviews/presentation/screens/review.dart';
import 'package:mool_e_task/l10n/app_localizations.dart';

const Color kBg = styling.cardSurface;
const Color kRed = styling.orange;
const Color kGreen = styling.green;
const Color kGreenLight = Color(0x408BD5BE);
const Color kBeige = styling.border;
const Color kText = styling.text_primary;
const Color kTextSoft = styling.text_secondary;

/// Une photo de fin de chantier : chemin de l'image + légende.
class JobPhoto {
  final String path;
  final String label;

  const JobPhoto(this.path, this.label);
}

class ClotureScreen extends StatefulWidget {
  final String missionId;
  final String demandeurId;
  final String prestataireId;
  final String personName;
  final String? personPhoto;
  final String serviceTitle;
  final String dateText;
  final int amount; // montant total final
  final int materialsAmount; // part "matériel" incluse dans le total
  final List<JobPhoto> photos;

  const ClotureScreen({
    super.key,
    required this.missionId,
    required this.demandeurId,
    required this.prestataireId,
    required this.personName,
    required this.serviceTitle,
    required this.dateText,
    required this.amount,
    this.personPhoto,
    this.materialsAmount = 0,
    this.photos = const [],
  });

  @override
  State<ClotureScreen> createState() => _ClotureScreenState();
}

class _ClotureScreenState extends State<ClotureScreen> {
  bool _travauxOk = false;
  bool _reglementOk = false;
  bool _confirming = false;

  bool get _canConfirm => _travauxOk && _reglementOk;

  String get _firstName => widget.personName.trim().split(' ').first;

  int get _mainAmount {
    final value = widget.amount - widget.materialsAmount;
    return value < 0 ? 0 : value;
  }

  String _formatPrice(int value, String currency) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return '$buffer $currency';
  }

  String get _initials {
    final parts =
        widget.personName.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Future<void> _goToAvis() async {
    setState(() => _confirming = true);
    await context.read<DemandesServiceCubit>().confirmMission(
          widget.missionId,
          widget.demandeurId,
        );
    if (!mounted) return;
    final requestState = context.read<DemandesServiceCubit>().state;
    if (requestState is DemandesServiceError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(requestState.message),
          backgroundColor: Colors.red.shade600,
        ),
      );
      setState(() => _confirming = false);
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LeaveReviewPage(
          missionId: widget.missionId,
          demandeurId: widget.demandeurId,
          prestataireId: widget.prestataireId,
          providerName: widget.personName,
          serviceTitle: widget.serviceTitle,
          closedLabel: widget.dateText,
          amountLabel: '${widget.amount} DA',
        ),
      ),
    );
    if (mounted) setState(() => _confirming = false);
  }

  void _reportDisagreement() {
    final t = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.reportDisagreementTitle),
        content: Text(t.reportDisagreementBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: kBg,
      appBar: _Page10TopBar(title: t.closureScreenTitle),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 2,
        onTabSelected: (index) {
          Navigator.popUntil(context, (route) => route.isFirst);
        },
        onAddPressed: () {},
      ),
      body: DefaultTextStyle.merge(
        style: const TextStyle(fontFamily: styling.fontFamily),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusBadge(t),
              const SizedBox(height: 10),
              _buildIntro(t),
              const SizedBox(height: 16),
              _buildStepper(t),
              const SizedBox(height: 16),
              _buildArtisanCard(t),
              const SizedBox(height: 16),
              _buildPhotos(t),
              const SizedBox(height: 16),
              _buildFinancialBreakdown(t),
              const SizedBox(height: 16),
              _buildValidation(t),
              const SizedBox(height: 16),
              _buildGuarantee(t),
              const SizedBox(height: 20),
              _buildButtons(t),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(AppLocalizations t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: kGreenLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_outline, size: 16, color: kGreen),
          const SizedBox(width: 6),
          Text(
            t.missionCompletedByProvider,
            style: const TextStyle(
              fontSize: 12,
              color: kGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntro(AppLocalizations t) {
    return Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 14, color: kTextSoft, height: 1.4),
        children: [
          TextSpan(text: t.closureIntroPrefix),
          TextSpan(
            text: widget.personName,
            style: const TextStyle(color: kText, fontWeight: FontWeight.bold),
          ),
          TextSpan(text: ' (${widget.serviceTitle}).'),
        ],
      ),
    );
  }

  Widget _buildStepper(AppLocalizations t) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Row(
            children: [
              _stepCircle(icon: Icons.check, bg: kGreen, fg: Colors.white),
              const Expanded(child: Divider(color: kGreen, thickness: 2)),
              _stepCircle(icon: Icons.edit_note, bg: kRed, fg: Colors.white),
              const Expanded(child: Divider(color: kBeige, thickness: 2)),
              _stepCircle(
                icon: Icons.rate_review_outlined,
                bg: kBeige,
                fg: kTextSoft,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t.stepArtisanDeclaration,
                style: const TextStyle(fontSize: 11, color: kTextSoft),
              ),
              Text(
                t.stepClientConfirmation,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: kRed,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                t.stepReviewReceipt,
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 11, color: kTextSoft),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepCircle({
    required IconData icon,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, size: 18, color: fg),
    );
  }

  Widget _buildArtisanCard(AppLocalizations t) {
    final photo = widget.personPhoto;

    return _card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: photo == null
                ? _initialsAvatar(52)
                : Image.asset(
                    photo,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        _initialsAvatar(52),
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
                        widget.personName,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: kBeige,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        t.wilayaAlgiers,
                        style: const TextStyle(fontSize: 11, color: kTextSoft),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(widget.serviceTitle,
                    style: const TextStyle(fontSize: 13, color: kTextSoft)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 14, color: kRed),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        t.initialQuoteSummary(
                          widget.dateText,
                          _formatPrice(widget.amount, t.currencyDa),
                        ),
                        style: const TextStyle(fontSize: 12, color: kTextSoft),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotos(AppLocalizations t) {
    final photos = widget.photos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.photo_camera_outlined, size: 16, color: kText),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                t.endOfWorkPhotosTitle,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              t.photosCountLabel(photos.length),
              style: const TextStyle(fontSize: 12, color: kTextSoft),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (photos.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: kBeige,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              t.noPhotosSubmitted,
              style: const TextStyle(fontSize: 12, color: kTextSoft),
            ),
          )
        else
          Row(
            children: [
              for (int i = 0; i < photos.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: _photoTile(photos[i].path, photos[i].label)),
              ],
            ],
          ),
      ],
    );
  }

  Widget _photoTile(String path, String label) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 120,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              path,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => _imageFallback(120),
            ),
            PositionedDirectional(
              start: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  label,
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialBreakdown(AppLocalizations t) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.receipt_long_outlined, size: 18, color: kText),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  t.financialBreakdownTitle,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: kGreenLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  t.matchesEstimateBadge,
                  style: const TextStyle(fontSize: 10, color: kGreen),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _priceLine(
            t.mainServiceLine,
            widget.serviceTitle,
            _formatPrice(_mainAmount, t.currencyDa),
          ),
          if (widget.materialsAmount > 0) ...[
            const SizedBox(height: 10),
            _priceLine(
              t.materialsSuppliesLine,
              t.materialsAgreedViaChat,
              _formatPrice(widget.materialsAmount, t.currencyDa),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: kBeige,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.finalTotalToPayUpper,
                            style: const TextStyle(
                              fontSize: 11,
                              color: kTextSoft,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t.validatedByArtisan,
                            style: const TextStyle(fontSize: 11, color: kGreen),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _formatPrice(widget.amount, t.currencyDa),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: kRed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.payments_outlined,
                          size: 18, color: kGreen),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.handToHandPaymentTitle,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              t.cashDirectlyToProvider(_firstName),
                              style: const TextStyle(
                                  fontSize: 12, color: kTextSoft),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceLine(String title, String subtitle, String price) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(fontSize: 12, color: kTextSoft)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(price,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildValidation(AppLocalizations t) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.checklist, size: 18, color: kText),
              const SizedBox(width: 6),
              Text(
                t.mutualValidationTitle,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _checkTile(
            value: _travauxOk,
            color: kGreen,
            title: t.workExecutedProperlyTitle,
            subtitle: t.workExecutedProperlySubtitle,
            onChanged: (v) => setState(() => _travauxOk = v ?? false),
          ),
          const SizedBox(height: 8),
          _checkTile(
            value: _reglementOk,
            color: kRed,
            title: t.cashPaymentDoneTitle,
            subtitle: t.cashPaymentDoneSubtitle(
              _formatPrice(widget.amount, t.currencyDa),
            ),
            onChanged: (v) => setState(() => _reglementOk = v ?? false),
          ),
        ],
      ),
    );
  }

  Widget _checkTile({
    required bool value,
    required Color color,
    required String title,
    required String subtitle,
    required ValueChanged<bool?> onChanged,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: kBeige,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: color,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(fontSize: 12, color: kTextSoft)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuarantee(AppLocalizations t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kGreenLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration:
                const BoxDecoration(color: kGreen, shape: BoxShape.circle),
            child: const Icon(Icons.shield_outlined,
                size: 18, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.guaranteeClosureTitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: kGreen,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  t.guaranteeClosureBody(_firstName),
                  style: const TextStyle(fontSize: 12, color: kTextSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(AppLocalizations t) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _canConfirm && !_confirming ? _goToAvis : null,
            icon: const Icon(Icons.thumb_up_alt_outlined, size: 18),
            label: _confirming
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
              t.confirmWorkUnlockReviewButton,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: kRed,
              foregroundColor: Colors.white,
              disabledBackgroundColor: kRed.withValues(alpha: 0.35),
              disabledForegroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _reportDisagreement,
            icon: const Icon(Icons.warning_amber_rounded, size: 18),
            label: Text(
              t.reportDisagreementButton,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: kBeige,
              foregroundColor: kText,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _imageFallback(double size) {
    return Container(
      width: size,
      height: size,
      color: kBeige,
      child: const Icon(Icons.image_not_supported_outlined, color: kTextSoft),
    );
  }

  // Avatar avec les initiales, quand la personne n'a pas de photo.
  Widget _initialsAvatar(double size) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: kGreenLight,
      child: Text(
        _initials,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: styling.text_on_mint,
        ),
      ),
    );
  }
}

class _Page10TopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const _Page10TopBar({required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: kBg,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: kText),
        onPressed: () => Navigator.pop(context),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          Image.asset(
            'assets/images/moulettask-logo-only.png',
            height: 22,
            errorBuilder: (context, error, stack) => const SizedBox(),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600, color: kText),
            ),
          ),
        ],
      ),
      actions: const [
        Padding(
          padding: EdgeInsetsDirectional.only(end: 12),
          child: CircleAvatar(
            radius: 16,
            backgroundColor: kBeige,
            backgroundImage: AssetImage('assets/images/profilepage10.png'),
          ),
        ),
      ],
    );
  }
}
