import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

class _SocialQuickLinkItem {
  final String id;
  final String title;

  /// Opened on tap.
  final String url;

  /// Open inside the app (our own website) rather than in the Facebook / YouTube / WhatsApp app.
  final bool inApp;
  final Color badgeColor;
  final String? svgIcon;
  final IconData? fallbackIcon;

  const _SocialQuickLinkItem({
    required this.id,
    required this.title,
    required this.url,
    this.inApp = false,
    required this.badgeColor,
    this.svgIcon,
    this.fallbackIcon,
  });
}

/// Static 4-column social & utility quick-links row rendered below FeaturedProductWidget.
class SocialQuickLinksWidget extends StatelessWidget {
  const SocialQuickLinksWidget({super.key});

  static const String _facebookSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="#FFFFFF">
  <path d="M14.5 13.5l.45-2.9h-2.8V8.72c0-.79.39-1.56 1.64-1.56h1.27V4.69S13.91 4.5 12.8 4.5c-2.3 0-3.8 1.39-3.8 3.92v2.18H6.45v2.9H9V20.5h3.15v-7h2.35z"/>
</svg>
''';

  static const String _youtubeSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none">
  <rect x="2" y="5" width="20" height="14" rx="4" fill="#FF0000"/>
  <path d="M10 9.2v5.6l5-2.8-5-2.8z" fill="#FFFFFF"/>
</svg>
''';

  static const String _whatsappSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="#FFFFFF">
  <path d="M12.04 3.5a8.44 8.44 0 0 0-7.24 12.8L3.7 20.3l4.12-1.08a8.45 8.45 0 1 0 4.22-15.72zm4.9 11.9c-.21.58-1.2 1.11-1.66 1.17-.42.06-.95.09-1.54-.1-.36-.11-.82-.27-1.4-.52-2.46-1.06-4.07-3.54-4.19-3.71-.12-.16-1-1.33-1-2.54 0-1.2.63-1.79.86-2.04.22-.25.49-.31.65-.31h.47c.15 0 .35-.06.55.42.21.5.7 1.71.76 1.83.06.12.1.27.02.43-.08.16-.12.27-.25.41-.12.14-.26.32-.37.43-.12.12-.25.26-.11.51.14.25.63 1.04 1.36 1.68.93.83 1.72 1.09 1.97 1.21.25.12.39.1.54-.06.14-.16.62-.72.78-.97.16-.25.33-.21.55-.12.23.08 1.44.68 1.68.8.25.12.41.18.47.29.06.1.06.6-.15 1.18z"/>
</svg>
''';

  static const List<_SocialQuickLinkItem> _items = [
    _SocialQuickLinkItem(
      id: 'facebook_page',
      title: 'ফেইজবুক পেইজ',
      url: 'https://www.facebook.com/share/1E1juQuzzV/?mibextid=wwXIfr',
      badgeColor: Color(0xFF1877F2),
      svgIcon: _facebookSvg,
    ),
    _SocialQuickLinkItem(
      id: 'youtube_video',
      title: 'ইউটিউব ভিডিও',
      url: 'https://youtube.com/@sourcebd2026?si=EZ1WPl6bMgyAN32z',
      badgeColor: Color(0xFFFF0000),
      svgIcon: _youtubeSvg,
    ),
    _SocialQuickLinkItem(
      id: 'whatsapp',
      title: 'হোয়াটস অ্যাপস',
      // WhatsApp chat with 01342666688 (wa.me wants the number with the country code, without + or the leading 0).
      url: 'https://wa.me/8801342666688',
      badgeColor: Color(0xFF25D366),
      svgIcon: _whatsappSvg,
    ),
    _SocialQuickLinkItem(
      id: 'hisabi_app',
      title: 'আয়ব্যয় হিসাবী অ্যাপ',
      url: 'https://ttop.com.bd/hisab',
      inApp: true,
      badgeColor: Color(0xFF0D9488),
      fallbackIcon: Icons.calculate_rounded,
    ),
  ];

  /// Facebook, YouTube and WhatsApp open in their own app when installed (otherwise the browser);
  /// the hisab page opens in an in-app browser tab.
  Future<void> _handleTap(BuildContext context, _SocialQuickLinkItem item) async {
    bool opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(item.url),
        mode: item.inApp ? LaunchMode.inAppBrowserView : LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      showCustomSnackBar('লিংকটি খোলা যায়নি', context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _items.map((item) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _handleTap(context, item),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).dividerColor.withOpacity(0.12),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildIconBadge(item),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 28,
                        child: Center(
                          child: Text(
                            item.title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textMedium.copyWith(
                              fontSize: 10.5,
                              height: 1.2,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildIconBadge(_SocialQuickLinkItem item) {
    // YouTube uses a crisp red rounded-rectangle logo with white play triangle inside a soft container.
    if (item.id == 'youtube_video' && item.svgIcon != null) {
      return Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: item.badgeColor.withOpacity(0.10),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: SvgPicture.string(
          item.svgIcon!,
          width: 28,
          height: 28,
        ),
      );
    }

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: item.badgeColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: item.badgeColor.withOpacity(0.25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: item.svgIcon != null
          ? SvgPicture.string(
              item.svgIcon!,
              width: 22,
              height: 22,
            )
          : Icon(
              item.fallbackIcon ?? Icons.apps_rounded,
              color: Colors.white,
              size: 22,
            ),
    );
  }
}
