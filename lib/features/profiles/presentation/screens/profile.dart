import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/main.dart';
import 'package:mool_e_task/core/cubits/auth_cubit.dart';
import 'package:mool_e_task/core/cubits/location_cubit.dart';
import 'package:mool_e_task/core/models/utilisateur_model.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/core/widgets/appbar.dart';
import 'package:mool_e_task/core/widgets/bottomBar.dart';
import 'package:mool_e_task/features/auth/presentation/screens/login.dart';
import 'package:mool_e_task/l10n/app_localizations.dart';

class ProfilPage extends StatefulWidget {
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onAddPressed;

  const ProfilPage({super.key, this.onTabSelected, this.onAddPressed});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authState = context.read<AuthCubit>().state;
      if (authState is! Authenticated) return;
      final cubit = context.read<LocationCubit>();
      await cubit.loadWilayas();
      if (mounted) await cubit.selectWilaya(authState.user.wilayaId);
    });
  }

  Future<void> _openEditProfileDialog(UtilisateurModel user) async {
    final t = AppLocalizations.of(context)!;
    final nameCtrl = TextEditingController(text: user.fullName);
    final phoneCtrl = TextEditingController(text: user.numeroTelephone);

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: styling.background_white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          t.editProfileTitle,
          style: styling.title_large.copyWith(fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: t.fullNameLabel),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Téléphone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.cancel, style: styling.body_medium),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: styling.orange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.save, style: styling.button_text),
          ),
        ],
      ),
    );
    if (!mounted) {
      nameCtrl.dispose();
      phoneCtrl.dispose();
      return;
    }
    if (shouldSave != true) {
      nameCtrl.dispose();
      phoneCtrl.dispose();
      return;
    }

    final nameParts = nameCtrl.text.trim().split(RegExp(r'\s+'));
    final phone = phoneCtrl.text.trim();
    nameCtrl.dispose();
    phoneCtrl.dispose();
    if (nameParts.length < 2 || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entrez un nom complet et un téléphone.')),
      );
      return;
    }

    final authCubit = context.read<AuthCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final error = await authCubit.updateProfile(
      prenom: nameParts.first,
      nom: nameParts.skip(1).join(' '),
      numeroTelephone: phone,
      wilayaId: user.wilayaId,
      communeId: user.communeId,
    );
    if (!mounted) return;
    if (error != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red.shade600),
      );
    }
  }

  void _openLanguageDialog() {
    final t = AppLocalizations.of(context)!;
    final currentCode = appLocale.value.languageCode;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: styling.background_white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          t.language,
          style: styling.title_large.copyWith(fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption(
              ctx: ctx,
              label: 'Français',
              code: 'fr',
              isSelected: currentCode == 'fr',
            ),
            const SizedBox(height: 8),
            _buildLanguageOption(
              ctx: ctx,
              label: 'العربية',
              code: 'ar',
              isSelected: currentCode == 'ar',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption({
    required BuildContext ctx,
    required String label,
    required String code,
    required bool isSelected,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        Navigator.pop(ctx);
        await setLanguage(code);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? styling.orange.withValues(alpha: 0.12)
              : styling.cardSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? styling.orange : styling.border,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: styling.title_medium.copyWith(
                  fontSize: 14,
                  color: isSelected ? styling.orange : styling.text_primary,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: styling.orange,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await context.read<AuthCubit>().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'U';
  }

  String _locationLabel(LocationState state, UtilisateurModel user) {
    if (state is LocationLoaded) {
      final wilaya = state.wilayas.where((item) => item.id == user.wilayaId);
      final commune = state.communes.where((item) => item.id == user.communeId);
      final names = [
        if (commune.isNotEmpty) commune.first.nomFr,
        if (wilaya.isNotEmpty) wilaya.first.nomFr,
      ];
      if (names.isNotEmpty) return names.join(', ');
    }
    return 'Wilaya ${user.wilayaId}';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final authState = context.watch<AuthCubit>().state;
    if (authState is! Authenticated) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = authState.user;
    final locationState = context.watch<LocationCubit>().state;
    final location = _locationLabel(locationState, user);
    return Scaffold(
      backgroundColor: styling.cardSurface,
      appBar: const CustomAppBar(),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 4,
        onTabSelected: widget.onTabSelected,
        onAddPressed: widget.onAddPressed,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMemberHeaderCard(t, user),
            const SizedBox(height: 14),
            _buildProfileCard(t, user, location),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t.mySpace,
                  style: styling.title_medium.copyWith(fontSize: 16),
                ),
                Text(
                  t.ongoingActivities,
                  style: styling.orange_text.copyWith(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildMonEspaceCard(t, user, location),
            const SizedBox(height: 22),
            Text(
              t.aboutAndLegal,
              style: styling.title_medium.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 10),
            _buildAboutLegalCard(t),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: TextButton.icon(
                onPressed: _logout,
                style: TextButton.styleFrom(
                  backgroundColor: styling.orange.withValues(alpha: 0.12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(
                  Icons.logout_rounded,
                  color: styling.orange,
                  size: 20,
                ),
                label: Text(
                  t.logoutFromApp,
                  style: styling.orange_text.copyWith(fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: Text(
                t.appVersionFooter,
                textAlign: TextAlign.center,
                style: styling.caption_small.copyWith(fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberHeaderCard(AppLocalizations t, UtilisateurModel user) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: styling.background_white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: styling.border.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: styling.cardSurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.people_alt_rounded,
              color: styling.orange,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.memberSpace,
                  style: styling.title_medium.copyWith(fontSize: 14),
                ),
                Text(
                  t.appCountryTitle,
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
    );
  }

  Widget _buildProfileCard(
    AppLocalizations t,
    UtilisateurModel user,
    String location,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: styling.background_white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: styling.border.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: styling.orange.withValues(alpha: 0.18),
                child: Text(
                  _initials(user.fullName),
                  style: styling.title_large.copyWith(
                    color: styling.orange,
                    fontSize: 18,
                  ),
                ),
              ),
              PositionedDirectional(
                bottom: -2,
                end: -2,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: styling.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shield_outlined,
                    color: Colors.white,
                    size: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        user.fullName,
                        style: styling.title_large.copyWith(fontSize: 17),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _openEditProfileDialog(user),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: styling.orange.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.edit_outlined,
                              color: styling.orange,
                              size: 13,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              t.edit,
                              style: styling.orange_text.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: styling.orange,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: styling.caption_small.copyWith(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: styling.cardSurface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: styling.border),
                      ),
                      child: Text(
                        t.individualClient,
                        style: styling.caption_small.copyWith(
                          color: styling.text_primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.star_border_rounded,
                      color: styling.orange,
                      size: 15,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      user.courriel,
                      style: styling.orange_text.copyWith(fontSize: 11.5),
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildMonEspaceCard(
    AppLocalizations t,
    UtilisateurModel user,
    String location,
  ) {
    final currentLocale = appLocale.value.languageCode;
    final currentLanguageLabel = currentLocale == 'ar' ? 'العربية' : 'Français';

    return Container(
      decoration: BoxDecoration(
        color: styling.background_white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: styling.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    _iconBox(
                      Icons.workspace_premium_outlined,
                      styling.orange.withValues(alpha: 0.14),
                      styling.orange,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.myReviewsReputation,
                            style: styling.title_medium.copyWith(fontSize: 14),
                          ),
                          Text(
                            user.numeroTelephone,
                            style: styling.caption_small.copyWith(
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: styling.cardSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: styling.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: styling.orange,
                            size: 15,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Compte actif',
                            style: styling.title_medium.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: styling.cardSurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        color: styling.green,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.biographie?.isNotEmpty == true
                                  ? user.biographie!
                                  : user.courriel,
                              style: styling.caption_small.copyWith(
                                fontStyle: FontStyle.italic,
                                color: styling.text_primary,
                                fontSize: 11.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.fullName,
                              style: styling.title_medium.copyWith(
                                fontSize: 11.5,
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
          ),
          const Divider(height: 1, color: styling.border),
          _buildMenuTile(
            icon: Icons.location_on_outlined,
            iconBg: styling.cardSurface,
            iconColor: styling.text_secondary,
            title: t.savedAddresses,
            subtitle: location,
            onTap: () => _openEditProfileDialog(user),
          ),
          const Divider(height: 1, color: styling.border),
          _buildMenuTile(
            icon: Icons.language_rounded,
            iconBg: styling.orange.withValues(alpha: 0.14),
            iconColor: styling.orange,
            title: t.language,
            subtitle: t.changeAppLanguage,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: styling.orange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                currentLanguageLabel,
                style: styling.orange_text.copyWith(fontSize: 12),
              ),
            ),
            onTap: _openLanguageDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildAboutLegalCard(AppLocalizations t) {
    return Container(
      decoration: BoxDecoration(
        color: styling.background_white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: styling.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          _buildMenuTile(
            icon: Icons.verified_user_outlined,
            iconBg: styling.cardSurface,
            iconColor: styling.text_secondary,
            title: t.dataProtection,
            subtitle: t.dataProtectionSubtitle,
            onTap: () {},
          ),
          const Divider(height: 1, color: styling.border),
          _buildMenuTile(
            icon: Icons.support_agent_outlined,
            iconBg: styling.green_background.withValues(alpha: 0.3),
            iconColor: styling.green,
            title: t.helpCenterSupport,
            subtitle: t.helpCenterSubtitle,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            _iconBox(icon, iconBg, iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: styling.title_medium.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: styling.caption_small.copyWith(fontSize: 11.5),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[trailing, const SizedBox(width: 6)],
            const Icon(
              Icons.chevron_right_rounded,
              color: styling.text_secondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconBox(IconData icon, Color bg, Color fg) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: fg, size: 20),
    );
  }
}
