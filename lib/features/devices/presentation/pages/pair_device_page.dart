import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/device.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../cubit/devices_cubit.dart';
import '../widgets/pair_device_form_card.dart';
import '../widgets/pair_device_hero.dart';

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
  bool _submitting = false;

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
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    _submitting = true;
    final Device? device = await context.read<DevicesCubit>().pair(
      deviceCode: _deviceCode.text,
      pairingCode: _requiresPairingCode ? _pairingCode.text : null,
      name: _name.text,
    );
    _submitting = false;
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
                  PairDeviceHero(brightness: brightness),
                  const SizedBox(height: 18),
                  if (state.error != null) ...<Widget>[
                    ErrorBanner(
                      message: state.error!,
                      onDismiss: () =>
                          context.read<DevicesCubit>().clearError(),
                    ),
                    const SizedBox(height: 12),
                  ],
                  PairDeviceFormCard(
                    formKey: _formKey,
                    deviceCodeController: _deviceCode,
                    nameController: _name,
                    pairingCodeController: _pairingCode,
                    requiresPairingCode: _requiresPairingCode,
                    busy: busy,
                    isDark: isDark,
                    onRequiresPairingCodeChanged: (bool value) {
                      setState(() {
                        _requiresPairingCode = value;
                        if (!value) _pairingCode.clear();
                      });
                    },
                    onSubmit: _submit,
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
