import 'package:flutter/material.dart';
import '../../../../core/enums/user_role.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../auth/domain/models/user_model.dart';

/// Translated name of a role ("Restaurant partner" / "रेस्टुरेन्ट साझेदार").
String roleLabel(BuildContext context, UserRole role) {
  final a = context.s.account;
  return switch (role) {
    UserRole.customer => a.roleCustomer,
    UserRole.restaurant => a.roleRestaurant,
    UserRole.rider => a.roleRider,
    UserRole.admin => a.roleAdmin,
  };
}

/// Up to two initials from a name; '?' when the name is empty.
String initialsOf(String name) {
  final parts =
      name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  final first = parts.first.characters.first;
  final last = parts.length > 1 ? parts.last.characters.first : '';
  return (first + last).toUpperCase();
}

/// Round avatar with an initials fallback and an optional camera button.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    required this.url,
    this.size = 60,
    this.isUploading = false,
    this.onChangePhoto,
  });

  final String name;
  final String? url;
  final double size;
  final bool isUploading;
  final VoidCallback? onChangePhoto;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hasUrl = url != null && url!.trim().isNotEmpty;
    final room = onChangePhoto == null ? 0 : 8;
    return SizedBox(
      width: size + room,
      height: size + room,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: size,
              height: size,
              decoration:
                  BoxDecoration(color: p.brandSoft, shape: BoxShape.circle),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.center,
              child: hasUrl
                  ? AppNetworkImage(
                      url: url,
                      width: size,
                      height: size,
                      fallbackIcon: Icons.person_rounded)
                  : Text(
                      initialsOf(name),
                      style: (size > 60 ? context.text.h1 : context.text.h2)
                          .copyWith(color: p.onBrandSoft),
                    ),
            ),
          ),
          if (isUploading)
            Positioned(
              left: 0,
              top: 0,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                    color: p.surface.withValues(alpha: 0.7),
                    shape: BoxShape.circle),
                alignment: Alignment.center,
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.4, color: p.brand),
                ),
              ),
            ),
          if (onChangePhoto != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: Tooltip(
                message: context.s.account.changePhoto,
                child: Material(
                  color: p.brand,
                  shape: CircleBorder(
                      side: BorderSide(color: p.surface, width: 2)),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: isUploading ? null : onChangePhoto,
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: Icon(Icons.photo_camera_outlined,
                          size: 16, color: p.onBrand),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Who is signed in, with "Edit".
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.user, required this.onEdit});

  final UserModel user;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final phone = user.phone?.trim() ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 0,
          AppSpacing.sm, AppSpacing.screenHorizontal),
      child: Row(
        children: [
          ProfileAvatar(name: user.fullName, url: user.avatarUrl),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.fullName.isEmpty ? user.email : user.fullName,
                    style: text.h2),
                Text(phone.isEmpty ? user.email : AppFormat.phone(phone),
                    style: text.secondary),
                if (!user.isCustomer)
                  Text(roleLabel(context, user.userRole),
                      style: text.secondary),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(textStyle: text.labelLarge),
            onPressed: onEdit,
            child: Text(context.s.account.edit),
          ),
        ],
      ),
    );
  }
}
