import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/device.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/app_text_field.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/slide_to_start_button.dart';
import '../../../../core/utils/validators.dart';
import '../cubit/devices_cubit.dart';

class PairDevicePage extends StatelessWidget {
  const PairDevicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PairDeviceView();
  }
}

class _PairDeviceView extends StatefulWidget {
  const _PairDeviceView();

  @override
  State<_PairDeviceView> createState() => _PairDeviceViewState();
}

class _PairDeviceViewState extends State<_PairDeviceView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _deviceCode = TextEditingController();
  final TextEditingController _pairingCode = TextEditingController();
  final TextEditingController _name = TextEditingController();

  bool _requiresPairingCode = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DevicesCubit>().clearError();
    });
  }

  @override
  void dispose() {
    _deviceCode.dispose();
    _pairingCode.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final Device? device = await context.read<DevicesCubit>().pair(
      deviceCode: _deviceCode.text,
      pairingCode: _requiresPairingCode ? _pairingCode.text : null,
      name: _name.text,
    );
    if (!mounted || device == null) return;

    showAppSnackBar(context, '${device.name} berhasil dipasangkan.');
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/devices');
    }
  }

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;
    final AppTextFieldStyle darkCardFieldStyle = AppTextFieldStyle(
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

    return BlocBuilder<DevicesCubit, DevicesState>(
      builder: (BuildContext context, DevicesState state) {
        final bool busy = state.mutating;

        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF0B131B) : Colors.white,
          appBar: AppHeader(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            leading: AppHeaderIconAction(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Kembali',
              size: 40,
              iconSize: 20,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            title: 'Pulse Pro Mini',
            subtitle: 'Pasangkan Perangkat',
          ),
          body: SafeArea(
            top: false,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: <Widget>[
                  // Hero 3D Product Image
                  Center(
                    child: Container(
                      height: 200,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Image.asset(
                        'assets/image/device_pulse_pro.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Category Pill Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE95D88),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.monitor_heart_outlined,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Pulse and Oxygen Saturation',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.typography.cardSubtitle.copyWith(
                            fontSize: 13,
                            color: AppColors.secondaryText(brightness),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (state.error != null) ...<Widget>[
                    ErrorBanner(
                      message: state.error!,
                      onDismiss: () =>
                          context.read<DevicesCubit>().clearError(),
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Bottom Dark Slate Pair Device Card
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF131F2B)
                          : const Color(0xFF1D3138),
                      borderRadius: BorderRadius.circular(28),
                      border: isDark
                          ? Border.all(
                              color: Colors.white.withValues(alpha: 0.08),
                            )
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
                          controller: _deviceCode,
                          enabled: !busy,
                          label: 'Kode perangkat',
                          hint: 'mis. ESP32-002',
                          prefixIcon: Icons.qr_code_2,
                          textInputAction: TextInputAction.next,
                          validator: validateDeviceCode,
                          style: darkCardFieldStyle,
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          controller: _name,
                          enabled: !busy,
                          label: 'Nama perangkat (opsional)',
                          hint: 'mis. Pulse Pro Mini',
                          prefixIcon: Icons.label_outline,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          style: darkCardFieldStyle,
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
                              value: _requiresPairingCode,
                              activeTrackColor: const Color(0xFF14B8A6),
                              onChanged: busy
                                  ? null
                                  : (bool value) {
                                      setState(() {
                                        _requiresPairingCode = value;
                                        if (!value) _pairingCode.clear();
                                      });
                                    },
                            ),
                          ],
                        ),
                        if (_requiresPairingCode) ...<Widget>[
                          const SizedBox(height: 4),
                          TextFormField(
                            controller: _pairingCode,
                            enabled: !busy,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            maxLength: 6,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 2,
                            ),
                            validator: (String? value) =>
                                validatePairingCode(value, required: true),
                            onFieldSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white.withValues(alpha: 0.08),
                              labelText: 'Kode pemasangan',
                              labelStyle: const TextStyle(
                                color: Color(0xFFCBD5E1),
                                fontSize: 12,
                              ),
                              counterText: '',
                              prefixIcon: const Icon(
                                Icons.pin_outlined,
                                color: Color(0xFF94A3B8),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.16),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: Color(0xFF5EEAD4),
                                ),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: Color(0xFFFB7185),
                                ),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: Color(0xFFFB7185),
                                ),
                              ),
                            ),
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
                          thumbColors: const <Color>[
                            Colors.white,
                            Colors.white,
                          ],
                          thumbIcon: Icons.bluetooth,
                          thumbIconColor: const Color(0xFF1D3138),
                          trailingIcon: null,
                          onCompleted: _submit,
                          onTrackTap: _submit,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
