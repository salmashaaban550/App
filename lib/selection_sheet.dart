import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets.dart';

/// Bottom sheet عام: يرجّع الاسم المختار.
Future<String?> showSelectionSheet(
    BuildContext context, {
      required String title,
      required List<String> options,
      required Widget Function(String) leadingBuilder,
    }) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.card,
    barrierColor: Colors.black.withOpacity(0.65),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
    builder: (_) => SizedBox(
      height: 478,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
        child: Column(children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
                color: AppColors.muted, borderRadius: BorderRadius.circular(AppRadius.pill)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 38,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(title, style: AppText.inter(20, FontWeight.w600)),
              CircleIconButton(icon: Icons.close, onTap: () => Navigator.pop(context)),
            ]),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: options.length,
              itemBuilder: (_, i) => InkWell(
                onTap: () => Navigator.pop(context, options[i]),
                child: SizedBox(
                  height: 56,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(children: [
                      leadingBuilder(options[i]),
                      const SizedBox(width: 12),
                      Text(options[i], style: AppText.inter(15, FontWeight.w600, h: 1.0)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    ),
  );
}
