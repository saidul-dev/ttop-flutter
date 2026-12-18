import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/notice/controllers/notice_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// The notices an admin has turned on, at the top of the home page; tap one to read it in full.
/// Takes no space when there is none.
class HomeNoticeWidget extends StatelessWidget {
  const HomeNoticeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final notices = context.watch<NoticeController>().notices;
    if (notices.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, Dimensions.paddingSizeSmall, Dimensions.paddingSizeDefault, 0),
      child: Column(children: [
        for (final notice in notices) ...[
          _NoticeCard(notice: notice),
          if (notice != notices.last) const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        ],
      ]),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  final AppNotice notice;

  const _NoticeCard({required this.notice});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Material(
      color: primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _showDetails(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: primary.withValues(alpha: 0.25)),
          ),
          child: Row(children: [
            Icon(Icons.campaign_outlined, color: primary, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(notice.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge?.color)),
            ),
            if (notice.details.isNotEmpty) Icon(Icons.chevron_right, color: primary),
          ]),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (sheetContext) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.75),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Icon(Icons.campaign_outlined, color: primary),
              const SizedBox(width: 8),
              Text('নোটিশ', style: textBold.copyWith(color: primary, fontSize: Dimensions.fontSizeDefault)),
            ]),
            const SizedBox(height: 12),
            SelectableText(notice.title, style: textBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            if (notice.updatedAt != null) ...[
              const SizedBox(height: 4),
              Text(DateFormat('dd MMM yyyy').format(notice.updatedAt!),
                  style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor)),
            ],
            if (notice.details.isNotEmpty) ...[
              const SizedBox(height: 12),
              SelectableText(notice.details, style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault, height: 1.5)),
            ],
          ]),
        ),
      ),
    );
  }
}
