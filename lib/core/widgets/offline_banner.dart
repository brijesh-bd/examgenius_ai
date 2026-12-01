import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/connectivity.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/l10n_ext.dart';

/// App-wide connection strip at the top of every screen: red "No internet
/// connection" while offline; green "Back online" for 2 s after reconnecting,
/// then it slides away. Never blocks touches below it.
class OfflineBanner extends ConsumerStatefulWidget {
  const OfflineBanner({super.key});

  @override
  ConsumerState<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends ConsumerState<OfflineBanner> {
  bool _showBackOnline = false;
  Timer? _hide;

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(connectivityProvider, (prev, online) {
      if (prev == false && online) {
        setState(() => _showBackOnline = true);
        _hide?.cancel();
        _hide = Timer(const Duration(seconds: 2), () {
          if (mounted) setState(() => _showBackOnline = false);
        });
      } else if (!online) {
        _hide?.cancel();
        setState(() => _showBackOnline = false);
      }
    });
    final online = ref.watch(connectivityProvider);
    final visible = !online || _showBackOnline;
    final l10n = context.l10n;
    final color = online ? AppColors.success : AppColors.error;

    return Align(
      alignment: Alignment.topCenter,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, -1),
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 250),
          child: IgnorePointer(
            child: Semantics(
              liveRegion: true,
              child: Material(
                color: color,
                elevation: 3,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                          color: AppColors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            online ? l10n.backOnline : l10n.noInternet,
                            style: AppTextStyles.labelBold.copyWith(
                              color: AppColors.white,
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
        ),
      ),
    );
  }
}
