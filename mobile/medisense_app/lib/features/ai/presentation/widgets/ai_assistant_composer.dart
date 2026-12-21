import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/widgets/app_text_field.dart';

class AiAssistantComposer extends StatelessWidget {
  const AiAssistantComposer({
    super.key,
    required this.controller,
    required this.loading,
    required this.onSend,
    required this.brightness,
  });

  final TextEditingController controller;
  final bool loading;
  final VoidCallback onSend;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground(brightness),
        border: Border(
          top: BorderSide(color: AppColors.cardBorder(brightness)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: AppTextField(
              controller: controller,
              hint: 'Tanyakan tentang kondisi vital Anda…',
              prefixIcon: Icons.chat_bubble_outline_rounded,
              enabled: !loading,
              textInputAction: TextInputAction.send,
              onFieldSubmitted: (_) => onSend(),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 48,
            width: 48,
            child: FilledButton(
              onPressed: loading ? null : onSend,
              style: FilledButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
              ),
              child: const Icon(Icons.send_rounded, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
