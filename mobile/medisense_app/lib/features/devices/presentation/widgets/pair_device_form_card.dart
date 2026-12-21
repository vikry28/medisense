import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/app_text_field.dart';
import '../../../../core/ui/widgets/slide_to_start_button.dart';
import '../../../../core/utils/validators.dart';

final AppTextFieldStyle pairDeviceFieldStyle = AppTextFieldStyle(
  fillColor: Colors.white.withValues(alpha: 0.08),
  borderColor: Colors.white.withValues(alpha: 0.16),
  enabledBorderColor: Colors.white.withValues(alpha: 0.16),
  focusedBorderColor: const Color(0xFF5EEAD4),
  errorBorderColor: const Color(0xFFFB7185),
  borderRadius: const BorderRadius.all(Radius.circular(16)),
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  textStyle: const TextStyle(
    color: Colors.white,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  ),
  labelStyle: const TextStyle(
    color: Color(0xFFCBD5E1),
    fontSize: 12,
    fontWeight: FontWeight.w600,
  ),
  hintStyle: TextStyle(
    color: Colors.white.withValues(alpha: 0.45),
    fontSize: 12,
  ),
  errorStyle: const TextStyle(color: Color(0xFFFDA4AF), fontSize: 11),
  iconColor: const Color(0xFF94A3B8),
);

class PairDeviceFormCard extends StatelessWidget {
  const PairDeviceFormCard({
    super.key,
    required this.formKey,
    required this.deviceCodeController,
    required this.nameController,
    required this.pairingCodeController,
    required this.requiresPairingCode,
    required this.busy,
    required this.onRequiresPairingCodeChanged,
    required this.onSubmit,
    this.isDark = false,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController deviceCodeController;
  final TextEditingController nameController;
  final TextEditingController pairingCodeController;
  final bool requiresPairingCode;
  final bool busy;
  final ValueChanged<bool> onRequiresPairingCodeChanged;
  final VoidCallback onSubmit;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131F2B) : const Color(0xFF1D3138),
        borderRadius: BorderRadius.circular(28),
        border: isDark
            ? Border.all(color: Colors.white.withValues(alpha: 0.08))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Pair Device',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pastikan perangkat menyala dan berada dalam jangkauan koneksi. Masukkan kode perangkat di bawah ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: deviceCodeController,
            enabled: !busy,
            label: 'Kode perangkat',
            hint: 'mis. ESP32-002',
            prefixIcon: Icons.qr_code_2,
            textInputAction: TextInputAction.next,
            validator: validateDeviceCode,
            style: pairDeviceFieldStyle,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: nameController,
            enabled: !busy,
            label: 'Nama perangkat (opsional)',
            hint: 'mis. Pulse Pro Mini',
            prefixIcon: Icons.label_outline,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            style: pairDeviceFieldStyle,
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'Gunakan kode pemasangan 6 digit',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Switch.adaptive(
                value: requiresPairingCode,
                activeTrackColor: const Color(0xFF14B8A6),
                onChanged: busy ? null : onRequiresPairingCodeChanged,
              ),
            ],
          ),
          if (requiresPairingCode) ...<Widget>[
            const SizedBox(height: 4),
            AppTextField(
              controller: pairingCodeController,
              enabled: !busy,
              label: 'Kode pemasangan',
              hint: '6 digit kode pemasangan',
              prefixIcon: Icons.pin_outlined,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              maxLength: 6,
              counterText: '',
              validator: (String? value) =>
                  validatePairingCode(value, required: true),
              onFieldSubmitted: (_) => onSubmit(),
              style: pairDeviceFieldStyle,
            ),
          ],
          const SizedBox(height: 18),
          SlideToStartButton(
            label: 'Connect',
            loadingLabel: 'Menghubungkan...',
            loading: busy,
            height: 58,
            thumbSize: 46,
            trackColor: const Color(0xFF31464E),
            thumbColors: const <Color>[Colors.white, Colors.white],
            thumbIcon: Icons.bluetooth,
            thumbIconColor: const Color(0xFF1D3138),
            trailingIcon: null,
            onCompleted: onSubmit,
            onTrackTap: onSubmit,
          ),
        ],
      ),
    );
  }
}
