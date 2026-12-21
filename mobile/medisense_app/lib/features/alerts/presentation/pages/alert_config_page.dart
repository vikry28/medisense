import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/alert.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_snackbar.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/inline_notice.dart';
import '../../../../core/ui/widgets/loading_view.dart';
import '../../../../core/ui/widgets/primary_button.dart';
import '../cubit/alert_config_cubit.dart';
import '../widgets/alert_config_connection_card.dart';
import '../widgets/alert_config_unavailable_card.dart';
import '../widgets/alert_threshold_card.dart';

class AlertConfigPage extends StatelessWidget {
  const AlertConfigPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AlertConfigCubit>(
      create: (BuildContext context) => getIt<AlertConfigCubit>(),
      child: const _AlertConfigView(),
    );
  }
}

class _AlertConfigView extends StatefulWidget {
  const _AlertConfigView();

  @override
  State<_AlertConfigView> createState() => _AlertConfigViewState();
}

class _AlertConfigViewState extends State<_AlertConfigView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AlertConfigCubit>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AlertConfigCubit, AlertConfigState>(
      listenWhen: (AlertConfigState previous, AlertConfigState current) {
        return current.info != null && current.info != previous.info;
      },
      listener: (BuildContext context, AlertConfigState state) {
        if (state.info == null) return;
        showAppSnackBar(context, state.info!);
        context.read<AlertConfigCubit>().clearFeedback();
      },
      builder: (BuildContext context, AlertConfigState state) {
        return Scaffold(
          appBar: AppHeader(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            leading: AppHeaderIconAction(
              icon: Icons.arrow_back_ios_new_rounded,
              tooltip: 'Kembali',
              size: 40,
              iconSize: 18,
              onTap: () {
                if (context.canPop()) context.pop();
              },
            ),
            title: 'Ambang peringatan',
            subtitle: 'Batas nilai vital & notifikasi',
            actions: <Widget>[
              AppHeaderIconAction(
                icon: Icons.refresh,
                tooltip: 'Muat ulang',
                size: 40,
                iconSize: 18,
                onTap: state.saving
                    ? () {}
                    : () => context.read<AlertConfigCubit>().load(),
              ),
            ],
          ),
          body: state.isLoading && !state.isReady
              ? const LoadingView(message: 'Memuat ambang…')
              : RefreshIndicator(
                  onRefresh: () => context.read<AlertConfigCubit>().load(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    children: <Widget>[
                      const InlineNotice(
                        message: 'Setiap tanda vital diperiksa terhadap rentangnya setelah tiap pembacaan. Nonaktifkan parameter untuk menghentikan peringatannya tanpa menghapus batas.',
                        tone: NoticeTone.info,
                        icon: Icons.notifications_active_outlined,
                      ),
                      const SizedBox(height: 16),
                      if (state.error != null) ...<Widget>[
                        ErrorBanner(
                          message: state.error!,
                          onDismiss: () =>
                              context.read<AlertConfigCubit>().clearFeedback(),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (!state.isReady)
                        AlertConfigUnavailableCard(
                          onRetry: () =>
                              context.read<AlertConfigCubit>().load(),
                        )
                      else ...<Widget>[
                        for (final AlertParameter parameter
                            in AlertParameter.values.where(
                              (AlertParameter parameter) =>
                                  parameter.isConfigurable,
                            )) ...<Widget>[
                          AlertThresholdCard(
                            parameter: parameter,
                            config: state.configFor(parameter),
                          ),
                          const SizedBox(height: 12),
                        ],
                        AlertConnectionCard(
                          info: state.configFor(
                            AlertParameter.deviceConnection,
                          ),
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          label: 'Simpan ambang',
                          icon: Icons.save_outlined,
                          loading: state.saving,
                          onPressed: () =>
                              context.read<AlertConfigCubit>().save(),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: state.saving
                              ? null
                              : () => context.read<AlertConfigCubit>().reset(),
                          icon: const Icon(Icons.restart_alt),
                          label: const Text('Atur ulang perubahan'),
                        ),
                        if (state.configs.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 14),
                          AlertConfigUpdatedAt(configs: state.configs),
                        ],
                      ],
                    ],
                  ),
                ),
        );
      },
    );
  }
}

