import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../core/app_fonts.dart';
import '../core/app_notification.dart';
import '../services/auth_service.dart';
import '../widgets/liquid_glass_switch.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String Function(String) tr;
  final VoidCallback toggleTheme;
  final Function(String) changeLanguageTo;
  final Function(String) rootChangeLanguageTo;
  final bool isDark;

  const ProfileScreen({
    super.key,
    required this.tr,
    required this.toggleTheme,
    required this.changeLanguageTo,
    required this.rootChangeLanguageTo,
    required this.isDark,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String selectedLanguage;
  late Future<Map<String, dynamic>> _profileFuture;

  @override
  void initState() {
    super.initState();
    selectedLanguage = _detectCurrentLanguage();
    _profileFuture = AuthService.getProfile();
  }

  String _detectCurrentLanguage() {
    return widget.tr("home") == "Home" ? "en" : "id";
  }

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get primaryText =>
      isDarkMode ? Colors.white : const Color(0xFF1D1D1F);

  Color get secondaryText =>
      isDarkMode ? Colors.white60 : const Color(0xFF6E6E73);

  Color get _normalDialogBarrierColor {
    return isDarkMode
        ? Colors.black.withOpacity(0.62)
        : const Color(0xFF1D1D1F).withOpacity(0.38);
  }

  String tr(String key) => widget.tr(key);

  String profileText(String key) {
    final isEnglish = selectedLanguage == "en";

    final id = {
      "levelMember": "Level Member",
      "member": "Member",
      "order": "Order",
      "orders": "Order",
      "changeProfilePhoto": "Ganti Foto Profil",
      "chooseNewProfilePhoto": "Pilih foto baru untuk profil kamu",
      "choosePhoto": "Pilih Foto",
      "photoUpdated": "Foto profil berhasil diperbarui",
      "close": "Tutup",
      "highestLevel": "Kamu sudah berada di level tertinggi.",
      "remainingToNext": "Kurang {count} order lagi menuju {level} Member.",
      "startsFromNewAccount": "Mulai dari akun baru",
      "unlockedAt": "Terbuka di {count} order",
      "updateUserName": "Perbarui nama user kamu",
      "updateEmail": "Perbarui email akun kamu",
      "updatePhone": "Perbarui nomor HP kamu",
      "emptyField": "{field} tidak boleh kosong",
      "invalidEmail": "Email tidak valid",
      "updatedField": "{field} berhasil diperbarui",
    };

    final en = {
      "levelMember": "Member Level",
      "member": "Member",
      "order": "Order",
      "orders": "Orders",
      "changeProfilePhoto": "Change Profile Photo",
      "chooseNewProfilePhoto": "Choose a new photo for your profile",
      "choosePhoto": "Choose Photo",
      "photoUpdated": "Profile photo updated successfully",
      "close": "Close",
      "highestLevel": "You are already at the highest level.",
      "remainingToNext": "{count} more orders to reach {level} Member.",
      "startsFromNewAccount": "Starts from a new account",
      "unlockedAt": "Unlocked at {count} orders",
      "updateUserName": "Update your user name",
      "updateEmail": "Update your account email",
      "updatePhone": "Update your phone number",
      "emptyField": "{field} cannot be empty",
      "invalidEmail": "Invalid email",
      "updatedField": "{field} updated successfully",
    };

    return isEnglish ? en[key] ?? key : id[key] ?? key;
  }

  String get selectedLanguageLabel {
    switch (selectedLanguage) {
      case "en":
        return "English";
      case "id":
      default:
        return "Indonesia";
    }
  }

  // ✅ DIUBAH: profile_photo sekarang sudah berupa URL langsung dari Firebase Storage
  String? _buildProfilePhotoUrl(Map<String, dynamic> user) {
    final rawPhoto = user["profile_photo"]?.toString().trim();
    if (rawPhoto == null || rawPhoto.isEmpty || rawPhoto == "null") {
      return null;
    }
    return rawPhoto; // Langsung return URL Firebase Storage
  }

  String _getMemberLevel(int totalOrders) {
    if (totalOrders >= 200) return "Diamond";
    if (totalOrders >= 100) return "Gold";
    if (totalOrders >= 50) return "Silver";
    return "Bronze";
  }

  Color _getMemberLevelColor(String level) {
    switch (level.toLowerCase()) {
      case "diamond":
        return const Color(0xFF00C7BE);
      case "gold":
        return const Color(0xFFFF9500);
      case "silver":
        return const Color(0xFF8E8E93);
      case "bronze":
      default:
        return const Color(0xFFB87333);
    }
  }

  IconData _getMemberLevelIcon(String level) {
    switch (level.toLowerCase()) {
      case "diamond":
        return Icons.diamond_rounded;
      case "gold":
        return Icons.star_rounded;
      case "silver":
        return Icons.workspace_premium_rounded;
      case "bronze":
      default:
        return Icons.shield_rounded;
    }
  }

  int _getNextLevelTarget(int totalOrders) {
    if (totalOrders < 50) return 50;
    if (totalOrders < 100) return 100;
    if (totalOrders < 200) return 200;
    return 200;
  }

  String _getNextLevelName(int totalOrders) {
    if (totalOrders < 50) return "Silver";
    if (totalOrders < 100) return "Gold";
    if (totalOrders < 200) return "Diamond";
    return "Diamond";
  }

  double _getMemberProgressValue(int totalOrders) {
    if (totalOrders >= 200) return 1.0;
    final target = _getNextLevelTarget(totalOrders);
    return (totalOrders / target).clamp(0.0, 1.0).toDouble();
  }

  BoxDecoration _buildCardDecoration({double radius = 24}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      color: isDarkMode
          ? Colors.white.withOpacity(0.065)
          : Colors.white.withOpacity(0.52),
      border: Border.all(
        color: isDarkMode
            ? Colors.white.withOpacity(0.12)
            : Colors.white.withOpacity(0.68),
        width: 0.9,
      ),
      boxShadow: [
        BoxShadow(
          color: isDarkMode
              ? Colors.black.withOpacity(0.18)
              : Colors.black.withOpacity(0.045),
          blurRadius: 24,
          spreadRadius: -10,
          offset: const Offset(0, 14),
        ),
      ],
    );
  }

  Widget _hoverScaleButton({
    required Widget child,
    required VoidCallback? onTap,
    double scale = 0.985,
    Duration duration = const Duration(milliseconds: 160),
  }) {
    return _HoverScaleButton(
      onTap: onTap,
      scale: scale,
      duration: duration,
      child: child,
    );
  }

  Widget _glassCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double radius = 24,
    EdgeInsetsGeometry? margin,
  }) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: padding,
            decoration: _buildCardDecoration(radius: radius),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _liquidDialogShell({required Widget child}) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.105)
                      : const Color(0xFFF8F5F6).withOpacity(0.82),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.16)
                        : Colors.white.withOpacity(0.88),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDarkMode ? 0.34 : 0.16),
                      blurRadius: 36,
                      spreadRadius: -14,
                      offset: const Offset(0, 22),
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(isDarkMode ? 0.035 : 0.34),
                      blurRadius: 18,
                      spreadRadius: -12,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _liquidTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required Color iconColor,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: AppFonts.style(color: primaryText, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: Icon(icon, color: iconColor, size: 22),
            filled: true,
            fillColor: isDarkMode
                ? Colors.white.withOpacity(0.055)
                : Colors.white.withOpacity(0.42),
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
            hintStyle: AppFonts.style(color: secondaryText, fontWeight: FontWeight.w500),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.10)
                    : Colors.white.withOpacity(0.62),
                width: 0.9,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: iconColor.withOpacity(0.70), width: 1.1),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  Widget _liquidPasswordField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required bool isHidden,
    required VoidCallback onToggleVisibility,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: TextField(
          controller: controller,
          obscureText: isHidden,
          style: AppFonts.style(color: primaryText, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: Icon(icon, color: const Color(0xFFFF3B30), size: 22),
            suffixIcon: IconButton(
              onPressed: onToggleVisibility,
              icon: Icon(
                isHidden ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                color: secondaryText,
                size: 22,
              ),
            ),
            filled: true,
            fillColor: isDarkMode
                ? Colors.white.withOpacity(0.055)
                : Colors.white.withOpacity(0.42),
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
            hintStyle: AppFonts.style(color: secondaryText, fontWeight: FontWeight.w500),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.10)
                    : Colors.white.withOpacity(0.62),
                width: 0.9,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(
                color: const Color(0xFFFF3B30).withOpacity(0.70),
                width: 1.1,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  void _showMessage(String message, {bool isSuccess = true}) {
    AppNotification.show(context, message: message, isSuccess: isSuccess);
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: AppFonts.style(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: primaryText,
        ),
      ),
    );
  }

  Widget _buildProfileHeader(Map<String, dynamic> user) {
    final fullName = user["full_name"]?.toString() ?? "AJP User";
    final totalOrders = int.tryParse(user["total_orders"]?.toString() ?? "0") ?? 0;
    final memberLevel = _getMemberLevel(totalOrders);
    final memberColor = _getMemberLevelColor(memberLevel);

    final photoUrl = _buildProfilePhotoUrl(user);
    final hasPhoto = photoUrl != null;

    return _hoverScaleButton(
      onTap: _showChangeProfilePhotoDialog,
      child: _glassCard(
        radius: 28,
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF3B30).withOpacity(isDarkMode ? 0.18 : 0.12),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFFFF3B30).withOpacity(0.18),
                      width: 0.9,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF3B30).withOpacity(0.16),
                        blurRadius: 18,
                        spreadRadius: -8,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    image: hasPhoto
                        ? DecorationImage(
                            image: NetworkImage(photoUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: !hasPhoto
                      ? const Icon(Icons.person_rounded, color: Color(0xFFFF3B30), size: 34)
                      : null,
                ),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: const Color(0xFF007AFF),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white,
                        width: 2,
                      ),
                    ),
                    child: const Icon(CupertinoIcons.camera_fill, color: Colors.white, size: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.style(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Icon(_getMemberLevelIcon(memberLevel), size: 16, color: memberColor),
                      const SizedBox(width: 6),
                      Text(
                        "$memberLevel ${profileText("member")}",
                        style: AppFonts.style(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: memberColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(CupertinoIcons.chevron_right, size: 18, color: secondaryText),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfoGroup({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String memberLevel,
    required int totalOrders,
  }) {
    return _glassCard(
      radius: 28,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildProfileInfoRow(
            icon: Icons.badge_outlined,
            label: tr("userName"),
            value: fullName,
            iconColor: const Color(0xFFFF3B30),
            showChevron: true,
            onTap: () {
              _showEditProfileDialog(
                title: tr("userName"),
                subtitle: profileText("updateUserName"),
                initialValue: fullName,
                fieldKey: "full_name",
                keyboardType: TextInputType.name,
                icon: Icons.badge_outlined,
                iconColor: const Color(0xFFFF3B30),
              );
            },
          ),
          _profileDivider(),
          _buildProfileInfoRow(
            icon: Icons.email_outlined,
            label: tr("email"),
            value: email,
            iconColor: const Color(0xFF007AFF),
            showChevron: true,
            onTap: () {
              _showEditProfileDialog(
                title: tr("email"),
                subtitle: profileText("updateEmail"),
                initialValue: email,
                fieldKey: "email",
                keyboardType: TextInputType.emailAddress,
                icon: Icons.email_outlined,
                iconColor: const Color(0xFF007AFF),
              );
            },
          ),
          _profileDivider(),
          _buildProfileInfoRow(
            icon: Icons.phone_outlined,
            label: tr("phoneNumber"),
            value: phoneNumber,
            iconColor: const Color(0xFF34C759),
            showChevron: true,
            onTap: () {
              _showEditProfileDialog(
                title: tr("phoneNumber"),
                subtitle: profileText("updatePhone"),
                initialValue: phoneNumber,
                fieldKey: "phone_number",
                keyboardType: TextInputType.phone,
                icon: Icons.phone_outlined,
                iconColor: const Color(0xFF34C759),
              );
            },
          ),
          _profileDivider(),
          _buildProfileInfoRow(
            icon: _getMemberLevelIcon(memberLevel),
            label: profileText("levelMember"),
            value: "$memberLevel • $totalOrders ${totalOrders == 1 ? profileText("order") : profileText("orders")}",
            iconColor: _getMemberLevelColor(memberLevel),
            showChevron: true,
            onTap: () {
              _showMemberLevelDialog(
                currentLevel: memberLevel,
                totalOrders: totalOrders,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    bool showChevron = false,
    VoidCallback? onTap,
  }) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(isDarkMode ? 0.16 : 0.10),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: iconColor.withOpacity(isDarkMode ? 0.10 : 0.08)),
            ),
            child: Icon(icon, color: iconColor, size: 23),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppFonts.style(fontSize: 12.5, fontWeight: FontWeight.w500, color: secondaryText),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.style(fontSize: 16, fontWeight: FontWeight.w700, color: primaryText),
                ),
              ],
            ),
          ),
          if (showChevron) ...[
            const SizedBox(width: 8),
            Icon(CupertinoIcons.chevron_right, size: 18, color: secondaryText),
          ],
        ],
      ),
    );

    if (!showChevron) return content;
    return _hoverScaleButton(onTap: onTap, child: content);
  }

  Widget _memberLevelStep({
    required String level,
    required int target,
    required int totalOrders,
    required IconData icon,
    required Color color,
  }) {
    final isUnlocked = totalOrders >= target;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isUnlocked
            ? color.withOpacity(isDarkMode ? 0.18 : 0.11)
            : Colors.white.withOpacity(isDarkMode ? 0.055 : 0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isUnlocked
              ? color.withOpacity(0.34)
              : Colors.white.withOpacity(isDarkMode ? 0.08 : 0.60),
          width: 0.9,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(isDarkMode ? 0.18 : 0.12),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$level ${profileText("member")}",
                  style: AppFonts.style(fontSize: 15.5, fontWeight: FontWeight.w900, color: primaryText),
                ),
                const SizedBox(height: 4),
                Text(
                  target == 0
                      ? profileText("startsFromNewAccount")
                      : profileText("unlockedAt").replaceAll("{count}", target.toString()),
                  style: AppFonts.style(fontSize: 12.8, fontWeight: FontWeight.w500, color: secondaryText),
                ),
              ],
            ),
          ),
          Icon(
            isUnlocked ? CupertinoIcons.check_mark_circled_solid : CupertinoIcons.lock,
            color: isUnlocked ? color : secondaryText,
            size: 21,
          ),
        ],
      ),
    );
  }

  Widget _profileDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 60),
      child: Container(
        height: 1,
        color: isDarkMode
            ? Colors.white.withOpacity(0.07)
            : Colors.black.withOpacity(0.045),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? value,
    Widget? trailing,
    VoidCallback? onTap,
    Color iconColor = const Color(0xFFFF3B30),
  }) {
    return _hoverScaleButton(
      onTap: onTap,
      child: _glassCard(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        radius: 24,
        child: Row(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(isDarkMode ? 0.16 : 0.10),
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: iconColor.withOpacity(isDarkMode ? 0.10 : 0.08)),
              ),
              child: Icon(icon, color: iconColor, size: 23),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: AppFonts.style(fontSize: 16, fontWeight: FontWeight.w700, color: primaryText),
              ),
            ),
            if (value != null) ...[
              Text(
                value,
                style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w500, color: secondaryText),
              ),
              const SizedBox(width: 8),
            ],
            trailing ?? Icon(CupertinoIcons.chevron_right, size: 18, color: secondaryText),
          ],
        ),
      ),
    );
  }

  void _selectLanguage(String langCode) {
    setState(() {
      selectedLanguage = langCode;
    });
    widget.changeLanguageTo(langCode);
  }

  Widget _appleLanguageOption({
    required BuildContext sheetContext,
    required String langCode,
    required String label,
  }) {
    final isSelected = selectedLanguage == langCode;

    return _hoverScaleButton(
      onTap: () {
        Navigator.pop(sheetContext);
        _selectLanguage(langCode);
      },
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF007AFF).withOpacity(isDarkMode ? 0.24 : 0.13)
              : Colors.white.withOpacity(isDarkMode ? 0.055 : 0.48),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF007AFF).withOpacity(0.42)
                : Colors.white.withOpacity(isDarkMode ? 0.08 : 0.62),
            width: 0.9,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF007AFF).withOpacity(isDarkMode ? 0.18 : 0.11),
              ),
              child: const Icon(CupertinoIcons.globe, color: Color(0xFF007AFF), size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppFonts.style(fontSize: 16, fontWeight: FontWeight.w700, color: primaryText),
              ),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: isSelected ? 1 : 0,
              child: const Icon(CupertinoIcons.check_mark_circled_solid, color: Color(0xFF007AFF), size: 22),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker() {
    showCupertinoModalPopup(
      context: context,
      barrierColor: _normalDialogBarrierColor,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 430),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.105)
                          : const Color(0xFFF8F5F6).withOpacity(0.84),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.15)
                            : Colors.white.withOpacity(0.88),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDarkMode ? 0.36 : 0.18),
                          blurRadius: 34,
                          spreadRadius: -12,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 42,
                          height: 5,
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: secondaryText.withOpacity(0.28),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        Text(
                          tr("language"),
                          textAlign: TextAlign.center,
                          style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.35, color: primaryText),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          tr("selectLanguage"),
                          textAlign: TextAlign.center,
                          style: AppFonts.style(fontSize: 13.5, fontWeight: FontWeight.w500, color: secondaryText),
                        ),
                        const SizedBox(height: 16),
                        _appleLanguageOption(sheetContext: sheetContext, langCode: "id", label: "Indonesia"),
                        const SizedBox(height: 10),
                        _appleLanguageOption(sheetContext: sheetContext, langCode: "en", label: "English"),
                        const SizedBox(height: 12),
                        _hoverScaleButton(
                          onTap: () => Navigator.pop(sheetContext),
                          child: Container(
                            height: 52,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isDarkMode
                                  ? Colors.white.withOpacity(0.075)
                                  : Colors.white.withOpacity(0.62),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDarkMode
                                    ? Colors.white.withOpacity(0.09)
                                    : Colors.white.withOpacity(0.78),
                                width: 0.9,
                              ),
                            ),
                            child: Text(
                              tr("cancel"),
                              style: AppFonts.style(fontSize: 16, fontWeight: FontWeight.w800, color: primaryText),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showMemberLevelDialog({
    required String currentLevel,
    required int totalOrders,
  }) {
    final currentColor = _getMemberLevelColor(currentLevel);
    final nextLevel = _getNextLevelName(totalOrders);
    final nextTarget = _getNextLevelTarget(totalOrders);
    final remainingOrders = totalOrders >= 200 ? 0 : nextTarget - totalOrders;
    final progressValue = _getMemberProgressValue(totalOrders);

    showDialog(
      context: context,
      barrierColor: _normalDialogBarrierColor,
      builder: (dialogContext) {
        return _liquidDialogShell(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: currentColor.withOpacity(isDarkMode ? 0.18 : 0.11),
                  border: Border.all(color: currentColor.withOpacity(0.24), width: 0.9),
                ),
                child: Icon(_getMemberLevelIcon(currentLevel), color: currentColor, size: 28),
              ),
              const SizedBox(height: 14),
              Text(
                "$currentLevel ${profileText("member")}",
                textAlign: TextAlign.center,
                style: AppFonts.style(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: primaryText),
              ),
              const SizedBox(height: 8),
              Text(
                totalOrders >= 200
                    ? profileText("highestLevel")
                    : profileText("remainingToNext")
                        .replaceAll("{count}", remainingOrders.toString())
                        .replaceAll("{level}", nextLevel),
                textAlign: TextAlign.center,
                style: AppFonts.style(fontSize: 14, height: 1.35, fontWeight: FontWeight.w500, color: secondaryText),
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progressValue,
                  minHeight: 9,
                  backgroundColor: isDarkMode
                      ? Colors.white.withOpacity(0.10)
                      : Colors.black.withOpacity(0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(currentColor),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "$totalOrders / $nextTarget ${totalOrders == 1 ? profileText("order") : profileText("orders")}",
                  style: AppFonts.style(fontSize: 12.5, fontWeight: FontWeight.w700, color: secondaryText),
                ),
              ),
              const SizedBox(height: 18),
              _memberLevelStep(level: "Bronze", target: 0, totalOrders: totalOrders, icon: Icons.shield_rounded, color: const Color(0xFFB87333)),
              _memberLevelStep(level: "Silver", target: 50, totalOrders: totalOrders, icon: Icons.workspace_premium_rounded, color: const Color(0xFF8E8E93)),
              _memberLevelStep(level: "Gold", target: 100, totalOrders: totalOrders, icon: Icons.star_rounded, color: const Color(0xFFFF9500)),
              _memberLevelStep(level: "Diamond", target: 200, totalOrders: totalOrders, icon: Icons.diamond_rounded, color: const Color(0xFF00C7BE)),
              const SizedBox(height: 8),
              _hoverScaleButton(
                onTap: () => Navigator.pop(dialogContext),
                child: Container(
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.white.withOpacity(0.075) : Colors.white.withOpacity(0.48),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDarkMode ? Colors.white.withOpacity(0.10) : Colors.white.withOpacity(0.60),
                      width: 0.9,
                    ),
                  ),
                  child: Text(profileText("close"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w800, color: primaryText)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ✅ DIUBAH: Upload foto ke Firebase Storage, bukan base64 ke PHP
  void _showChangeProfilePhotoDialog() {
    bool isSaving = false;

    showDialog(
      context: context,
      barrierColor: _normalDialogBarrierColor,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return _liquidDialogShell(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFF3B30).withOpacity(isDarkMode ? 0.16 : 0.10),
                      border: Border.all(color: const Color(0xFFFF3B30).withOpacity(0.18), width: 0.9),
                    ),
                    child: const Icon(CupertinoIcons.camera_fill, color: Color(0xFFFF3B30), size: 25),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    profileText("changeProfilePhoto"),
                    textAlign: TextAlign.center,
                    style: AppFonts.style(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: primaryText),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    profileText("chooseNewProfilePhoto"),
                    textAlign: TextAlign.center,
                    style: AppFonts.style(fontSize: 14, height: 1.35, fontWeight: FontWeight.w500, color: secondaryText),
                  ),
                  const SizedBox(height: 18),
                  _hoverScaleButton(
                    onTap: isSaving
                        ? null
                        : () async {
                            try {
                              final picker = ImagePicker();
                              final image = await picker.pickImage(
                                source: ImageSource.gallery,
                                imageQuality: 75,
                              );

                              if (image == null) return;

                              setDialogState(() => isSaving = true);

                              // ✅ Upload ke Firebase Storage
                              final uid = AuthService.currentUserId!;
                              final bytes = await image.readAsBytes();
                              final ext = image.name.split('.').last;
                              final storageRef = FirebaseStorage.instance
                                  .ref()
                                  .child('profile_photos')
                                  .child('$uid.$ext');

                              await storageRef.putData(bytes);
                              final downloadUrl = await storageRef.getDownloadURL();

                              // ✅ Simpan URL ke Firestore
                              await AuthService.updateProfilePhoto(
                                downloadUrl: downloadUrl,
                              );

                              if (!mounted) return;

                              PaintingBinding.instance.imageCache.clear();
                              PaintingBinding.instance.imageCache.clearLiveImages();

                              setState(() {
                                _profileFuture = AuthService.getProfile();
                              });

                              Navigator.pop(dialogContext);
                              _showMessage(profileText("photoUpdated"));
                            } catch (e) {
                              _showMessage(
                                e.toString().replaceFirst("Exception: ", ""),
                                isSuccess: false,
                              );
                            } finally {
                              if (mounted) {
                                setDialogState(() => isSaving = false);
                              }
                            }
                          },
                    child: Container(
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF007AFF),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(color: const Color(0xFF007AFF).withOpacity(0.24), blurRadius: 18, spreadRadius: -8, offset: const Offset(0, 9)),
                        ],
                      ),
                      child: isSaving
                          ? const CupertinoActivityIndicator(color: Colors.white, radius: 10)
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(CupertinoIcons.photo, color: Colors.white, size: 20),
                                const SizedBox(width: 8),
                                Text(profileText("choosePhoto"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white)),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _hoverScaleButton(
                    onTap: isSaving ? null : () => Navigator.pop(dialogContext),
                    child: Container(
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.white.withOpacity(0.075) : Colors.white.withOpacity(0.48),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDarkMode ? Colors.white.withOpacity(0.10) : Colors.white.withOpacity(0.60),
                          width: 0.9,
                        ),
                      ),
                      child: Text(tr("cancel"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w800, color: primaryText)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showEditProfileDialog({
    required String title,
    required String subtitle,
    required String initialValue,
    required String fieldKey,
    required TextInputType keyboardType,
    required IconData icon,
    required Color iconColor,
  }) {
    final controller = TextEditingController(text: initialValue == "-" ? "" : initialValue);
    bool isSaving = false;

    showDialog(
      context: context,
      barrierColor: _normalDialogBarrierColor,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return _liquidDialogShell(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: iconColor.withOpacity(isDarkMode ? 0.16 : 0.10),
                      border: Border.all(color: iconColor.withOpacity(0.18), width: 0.9),
                    ),
                    child: Icon(icon, color: iconColor, size: 26),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    "Edit $title",
                    textAlign: TextAlign.center,
                    style: AppFonts.style(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: primaryText),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: AppFonts.style(fontSize: 14, height: 1.35, fontWeight: FontWeight.w500, color: secondaryText),
                  ),
                  const SizedBox(height: 18),
                  _liquidTextField(
                    controller: controller,
                    hintText: title,
                    icon: icon,
                    iconColor: iconColor,
                    keyboardType: keyboardType,
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: _hoverScaleButton(
                          onTap: isSaving ? null : () => Navigator.pop(dialogContext),
                          child: Container(
                            height: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isDarkMode ? Colors.white.withOpacity(0.075) : Colors.white.withOpacity(0.48),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDarkMode ? Colors.white.withOpacity(0.10) : Colors.white.withOpacity(0.60),
                                width: 0.9,
                              ),
                            ),
                            child: Text(tr("cancel"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w800, color: primaryText)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _hoverScaleButton(
                          onTap: isSaving
                              ? null
                              : () async {
                                  final newValue = controller.text.trim();

                                  if (newValue.isEmpty) {
                                    _showMessage(
                                      profileText("emptyField").replaceAll("{field}", title),
                                      isSuccess: false,
                                    );
                                    return;
                                  }

                                  if (fieldKey == "email" && !newValue.contains("@")) {
                                    _showMessage(profileText("invalidEmail"), isSuccess: false);
                                    return;
                                  }

                                  setDialogState(() => isSaving = true);

                                  try {
                                    await AuthService.updateProfile(
                                      fullName: fieldKey == "full_name" ? newValue : null,
                                      email: fieldKey == "email" ? newValue : null,
                                      phoneNumber: fieldKey == "phone_number" ? newValue : null,
                                    );

                                    if (!mounted) return;

                                    setState(() {
                                      _profileFuture = AuthService.getProfile();
                                    });

                                    Navigator.pop(dialogContext);
                                    _showMessage(profileText("updatedField").replaceAll("{field}", title));
                                  } catch (e) {
                                    _showMessage(
                                      e.toString().replaceFirst("Exception: ", ""),
                                      isSuccess: false,
                                    );
                                  } finally {
                                    if (mounted) setDialogState(() => isSaving = false);
                                  }
                                },
                          child: Container(
                            height: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFF007AFF),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFF007AFF).withOpacity(0.24), blurRadius: 18, spreadRadius: -8, offset: const Offset(0, 9)),
                              ],
                            ),
                            child: isSaving
                                ? const CupertinoActivityIndicator(color: Colors.white, radius: 10)
                                : Text(tr("save"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    bool isSaving = false;
    bool isCurrentPasswordHidden = true;
    bool isNewPasswordHidden = true;
    bool isConfirmPasswordHidden = true;

    showDialog(
      context: context,
      barrierColor: _normalDialogBarrierColor,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return _liquidDialogShell(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFF9500).withOpacity(isDarkMode ? 0.16 : 0.10),
                      border: Border.all(color: const Color(0xFFFF9500).withOpacity(0.18), width: 0.9),
                    ),
                    child: const Icon(CupertinoIcons.lock_shield, color: Color(0xFFFF9500), size: 26),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tr("changePassword"),
                    textAlign: TextAlign.center,
                    style: AppFonts.style(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: primaryText),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr("currentPassword"),
                    textAlign: TextAlign.center,
                    style: AppFonts.style(fontSize: 14, height: 1.35, fontWeight: FontWeight.w500, color: secondaryText),
                  ),
                  const SizedBox(height: 18),
                  _liquidPasswordField(
                    controller: currentPasswordController,
                    hintText: tr("currentPassword"),
                    icon: CupertinoIcons.lock,
                    isHidden: isCurrentPasswordHidden,
                    onToggleVisibility: () => setDialogState(() => isCurrentPasswordHidden = !isCurrentPasswordHidden),
                  ),
                  const SizedBox(height: 12),
                  _liquidPasswordField(
                    controller: newPasswordController,
                    hintText: tr("newPassword"),
                    icon: CupertinoIcons.lock_rotation,
                    isHidden: isNewPasswordHidden,
                    onToggleVisibility: () => setDialogState(() => isNewPasswordHidden = !isNewPasswordHidden),
                  ),
                  const SizedBox(height: 12),
                  _liquidPasswordField(
                    controller: confirmPasswordController,
                    hintText: tr("confirmPassword"),
                    icon: CupertinoIcons.check_mark_circled,
                    isHidden: isConfirmPasswordHidden,
                    onToggleVisibility: () => setDialogState(() => isConfirmPasswordHidden = !isConfirmPasswordHidden),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: _hoverScaleButton(
                          onTap: isSaving ? null : () => Navigator.pop(dialogContext),
                          child: Container(
                            height: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isDarkMode ? Colors.white.withOpacity(0.075) : Colors.white.withOpacity(0.48),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDarkMode ? Colors.white.withOpacity(0.10) : Colors.white.withOpacity(0.60),
                                width: 0.9,
                              ),
                            ),
                            child: Text(tr("cancel"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w800, color: primaryText)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _hoverScaleButton(
                          onTap: isSaving
                              ? null
                              : () async {
                                  final currentPassword = currentPasswordController.text.trim();
                                  final newPassword = newPasswordController.text.trim();
                                  final confirmPassword = confirmPasswordController.text.trim();

                                  if (currentPassword.isEmpty) {
                                    _showMessage(tr("currentPasswordRequired"), isSuccess: false);
                                    return;
                                  }

                                  if (newPassword.length < 6) {
                                    _showMessage(tr("newPasswordMin"), isSuccess: false);
                                    return;
                                  }

                                  if (newPassword != confirmPassword) {
                                    _showMessage(tr("passwordNotMatch"), isSuccess: false);
                                    return;
                                  }

                                  setDialogState(() => isSaving = true);

                                  try {
                                    await AuthService.changePassword(
                                      currentPassword: currentPassword,
                                      newPassword: newPassword,
                                    );

                                    if (!mounted) return;

                                    Navigator.pop(dialogContext);
                                    _showMessage(tr("passwordChanged"));
                                  } catch (e) {
                                    _showMessage(e.toString().replaceFirst("Exception: ", ""), isSuccess: false);
                                  } finally {
                                    if (mounted) setDialogState(() => isSaving = false);
                                  }
                                },
                          child: Container(
                            height: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF3B30),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFFFF3B30).withOpacity(0.24), blurRadius: 18, spreadRadius: -8, offset: const Offset(0, 9)),
                              ],
                            ),
                            child: isSaving
                                ? const CupertinoActivityIndicator(color: Colors.white, radius: 10)
                                : Text(tr("save"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      barrierColor: _normalDialogBarrierColor,
      builder: (_) {
        return _liquidDialogShell(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFF3B30).withOpacity(isDarkMode ? 0.16 : 0.10),
                  border: Border.all(color: const Color(0xFFFF3B30).withOpacity(0.18), width: 0.9),
                ),
                child: const Icon(Icons.logout_rounded, color: Color(0xFFFF3B30), size: 28),
              ),
              const SizedBox(height: 18),
              Text(
                tr("logoutTitle"),
                textAlign: TextAlign.center,
                style: AppFonts.style(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: primaryText),
              ),
              const SizedBox(height: 10),
              Text(
                tr("logoutMessage"),
                textAlign: TextAlign.center,
                style: AppFonts.style(fontSize: 14.5, height: 1.35, fontWeight: FontWeight.w500, color: secondaryText),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _hoverScaleButton(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isDarkMode ? Colors.white.withOpacity(0.075) : Colors.white.withOpacity(0.48),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isDarkMode ? Colors.white.withOpacity(0.10) : Colors.white.withOpacity(0.60),
                            width: 0.9,
                          ),
                        ),
                        child: Text(tr("cancel"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w800, color: primaryText)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _hoverScaleButton(
                      onTap: () async {
                        Navigator.pop(context);
                        await _logout();
                      },
                      child: Container(
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF3B30),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(color: const Color(0xFFFF3B30).withOpacity(0.24), blurRadius: 18, spreadRadius: -8, offset: const Offset(0, 9)),
                          ],
                        ),
                        child: Text(tr("logoutConfirm"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _logout() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(
          isDark: widget.isDark,
          toggleTheme: widget.toggleTheme,
          changeLanguageTo: widget.rootChangeLanguageTo,
          tr: widget.tr,
        ),
      ),
      (route) => false,
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CupertinoActivityIndicator(radius: 15));
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: _glassCard(
          padding: const EdgeInsets.all(22),
          radius: 28,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(CupertinoIcons.exclamationmark_triangle_fill, color: Color(0xFFFF3B30), size: 38),
              const SizedBox(height: 14),
              Text(tr("failedLoadProfile"), style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w800, color: primaryText)),
              const SizedBox(height: 8),
              Text(tr("tryOpenProfileAgain"), textAlign: TextAlign.center, style: AppFonts.style(color: secondaryText, height: 1.35)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent(Map<String, dynamic> user) {
    final fullName = user["full_name"]?.toString() ?? "-";
    final email = user["email"]?.toString() ?? "-";
    final phoneNumber = user["phone_number"]?.toString() ?? "-";
    final totalOrders = int.tryParse(user["total_orders"]?.toString() ?? "0") ?? 0;
    final memberLevel = _getMemberLevel(totalOrders);

    return SingleChildScrollView(
      key: const PageStorageKey<String>('profile-scroll'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 140),
      child: Column(
        children: [
          _buildProfileHeader(user),
          const SizedBox(height: 28),
          _buildSectionTitle(tr("profile")),
          const SizedBox(height: 14),
          _buildProfileInfoGroup(
            fullName: fullName,
            email: email,
            phoneNumber: phoneNumber,
            memberLevel: memberLevel,
            totalOrders: totalOrders,
          ),
          const SizedBox(height: 18),
          _buildSectionTitle(tr("settings")),
          const SizedBox(height: 14),
          _buildSettingsTile(
            icon: CupertinoIcons.moon_stars,
            title: tr("darkMode"),
            iconColor: const Color(0xFF5856D6),
            trailing: LiquidGlassSwitch(
              value: isDarkMode,
              isDark: isDarkMode,
              onChanged: (_) {
                widget.toggleTheme();
              },
            ),
          ),
          _buildSettingsTile(
            icon: CupertinoIcons.lock_shield,
            title: tr("changePassword"),
            iconColor: const Color(0xFFFF9500),
            onTap: _showChangePasswordDialog,
          ),
          _buildSettingsTile(
            icon: CupertinoIcons.globe,
            title: tr("language"),
            value: selectedLanguageLabel,
            iconColor: const Color(0xFF007AFF),
            onTap: _showLanguagePicker,
          ),
          const SizedBox(height: 18),
          _hoverScaleButton(
            onTap: _showLogoutConfirmation,
            child: IgnorePointer(
              child: SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B30),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(
                    tr("logout"),
                    style: AppFonts.style(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    selectedLanguage = _detectCurrentLanguage();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        top: false,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _profileFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingState();
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return _buildErrorState();
            }
            return _buildProfileContent(snapshot.data!);
          },
        ),
      ),
    );
  }
}

class _HoverScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final Duration duration;

  const _HoverScaleButton({
    required this.child,
    required this.onTap,
    required this.scale,
    required this.duration,
  });

  @override
  State<_HoverScaleButton> createState() => _HoverScaleButtonState();
}

class _HoverScaleButtonState extends State<_HoverScaleButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final activeScale = _isPressed
        ? widget.scale
        : _isHovered
            ? 1.018
            : 1.0;

    return MouseRegion(
      cursor: widget.onTap == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) {
        if (widget.onTap == null) return;
        setState(() => _isHovered = true);
      },
      onExit: (_) {
        if (widget.onTap == null) return;
        setState(() {
          _isHovered = false;
          _isPressed = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: widget.onTap == null ? null : (_) => setState(() => _isPressed = true),
        onTapUp: widget.onTap == null ? null : (_) => setState(() => _isPressed = false),
        onTapCancel: widget.onTap == null ? null : () => setState(() => _isPressed = false),
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: activeScale,
          duration: widget.duration,
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: _isPressed ? 0.86 : 1,
            duration: widget.duration,
            curve: Curves.easeOutCubic,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}