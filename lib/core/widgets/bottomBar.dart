import 'package:flutter/material.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/home/presentation/screens/accueil.dart';
import 'package:mool_e_task/features/profiles/presentation/screens/profile.dart';
import 'package:mool_e_task/features/service_proposals/presentation/screens/addService.dart';
import 'package:mool_e_task/features/service_requests/presentation/screens/Mesdemandes.dart';
import 'package:mool_e_task/l10n/app_localizations.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onAddPressed;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    this.onTabSelected,
    this.onAddPressed,
  });

  void _navigateToTab(BuildContext context, int index) {
    if (index == currentIndex) return;

    if (onTabSelected != null) {
      onTabSelected!(index);
      return;
    }

    Widget? destination;
    switch (index) {
      case 0:
        destination = const accueil(showSearchAndFilters: false);
        break;
      case 1:
        destination = const accueil(showSearchAndFilters: true);
        break;
      case 3:
        destination = const MesDemandesScreen();
        break;
      case 4:
        destination = const ProfilPage();
        break;
    }

    if (destination != null) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => destination!),
        (_) => false,
      );
    }
  }

  void _handleAdd(BuildContext context) {
    if (onAddPressed != null) {
      onAddPressed!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PublishServicePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      decoration: const BoxDecoration(
        color: styling.cardSurface,
        border: Border(
          top: BorderSide(color: styling.border, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  _buildNavItem(
                    context: context,
                    index: 0,
                    icon: Icons.home_outlined,
                    label: t.navHome,
                  ),
                  _buildNavItem(
                    context: context,
                    index: 1,
                    icon: Icons.explore_outlined,
                    label: t.navExplore,
                  ),
                  const Spacer(), // Reserves exact center space for the + button
                  _buildNavItem(
                    context: context,
                    index: 3,
                    icon: Icons.assignment_outlined,
                    label: t.navRequests,
                  ),
                  _buildNavItem(
                    context: context,
                    index: 4,
                    icon: Icons.person_outline,
                    label: t.navProfile,
                  ),
                ],
              ),
              Positioned(
                top: -12,
                child: GestureDetector(
                  onTap: () => _handleAdd(context),
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: styling.green_hover,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: styling.text_primary.withValues(alpha: 0.16),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add,
                      color: styling.text_on_button,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool isSelected = currentIndex == index;
    final Color color =
        isSelected ? styling.text_orange : styling.text_secondary;

    return Expanded(
      child: InkWell(
        onTap: () => _navigateToTab(context, index),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: SizedBox(
          height: 72,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: styling.fontFamily,
                  color: color,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
