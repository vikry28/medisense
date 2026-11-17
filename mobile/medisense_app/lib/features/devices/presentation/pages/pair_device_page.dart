import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/device.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/inline_notice.dart';
import '../../../../core/ui/widgets/primary_button.dart';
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

    showAppSnackBar(context, '${device.name} is now paired.');
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/devices');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return BlocBuilder<DevicesCubit, DevicesState>(
      builder: (BuildContext context, DevicesState state) {
        final bool busy = state.mutating;

        return Scaffold(
          appBar: AppBar(title: const Text('Pair a device')),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: <Widget>[
                  const InlineNotice(
                    message: 'Power on the sensor and keep it close to your phone. The device code is printed on the case or shown on its display.',
                    tone: NoticeTone.info,
                    icon: Icons.sensors,
                  ),
                  const SizedBox(height: 18),
                  if (state.error != null) ...<Widget>[
                    ErrorBanner(
                      message: state.error!,
                      onDismiss: () =>
                          context.read<DevicesCubit>().clearError(),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: _deviceCode,
                    enabled: !busy,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.next,
                    validator: validateDeviceCode,
                    decoration: const InputDecoration(
                      labelText: 'Device code',
                      hintText: 'e.g. MS-A1B2C3',
                      prefixIcon: Icon(Icons.qr_code_2),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _name,
                    enabled: !busy,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Device name (optional)',
                      hintText: 'e.g. Living room',
                      prefixIcon: Icon(Icons.label_outline),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _requiresPairingCode,
                    onChanged: busy
                        ? null
                        : (bool value) {
                            setState(() {
                              _requiresPairingCode = value;
                              if (!value) _pairingCode.clear();
                            });
                          },
                    title: const Text('This device uses a pairing code'),
                    subtitle: const Text(
                      'The 6-digit code is shown on the device while pairing.',
                    ),
                  ),
                  if (_requiresPairingCode) ...<Widget>[
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _pairingCode,
                      enabled: !busy,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      maxLength: 6,
                      validator: (String? value) =>
                          validatePairingCode(value, required: true),
                      onFieldSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        labelText: 'Pairing code',
                        counterText: '',
                        prefixIcon: Icon(Icons.pin_outlined),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  PrimaryButton(
                    label: 'Pair device',
                    icon: Icons.add_link,
                    loading: busy,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Pairing links the device to your account. You can rename or unpair it at any time.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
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
