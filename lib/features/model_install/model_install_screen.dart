import 'package:material_ui/material_ui.dart';
import 'package:frontal/features/chat/chat_controller.dart';
import 'package:frontal/routing/app_router.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/widgets/app_button.dart';
import 'package:frontal/widgets/app_icons.dart';
import 'package:frontal/widgets/app_pressable.dart';
import 'package:frontal/widgets/hairline.dart';
import 'package:frontal/widgets/theme_toggle.dart';
import 'package:frontal/widgets/wordmark.dart';
import 'package:go_router/go_router.dart';

enum _InstallPhase { idle, downloading, paused, done }

class ModelInstallScreen extends StatefulWidget {
  const ModelInstallScreen({super.key});

  @override
  State<ModelInstallScreen> createState() => _ModelInstallScreenState();
}

class _ModelInstallScreenState extends State<ModelInstallScreen>
    with SingleTickerProviderStateMixin {
  _InstallPhase _phase = _InstallPhase.idle;
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );

  static const double _totalGb = 1.8;

  @override
  void initState() {
    super.initState();
    _progress.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _phase = _InstallPhase.done);
        ChatScope.of(context).setModelInstalled(true);
        Future<void>.delayed(const Duration(milliseconds: 420), () {
          if (mounted) {
            context.go(AppRoutes.chat);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _start() {
    setState(() => _phase = _InstallPhase.downloading);
    _progress.forward();
  }

  void _pause() {
    _progress.stop();
    setState(() => _phase = _InstallPhase.paused);
  }

  void _resume() {
    setState(() => _phase = _InstallPhase.downloading);
    _progress.forward();
  }

  void _skip() {
    context.go(AppRoutes.chat);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 16, 0),
              child: Row(
                children: [
                  const Wordmark(size: 22),
                  const Spacer(),
                  AppPressable(
                    onTap: _skip,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    semanticLabel: 'Skip model install',
                    child: Text('Skip', style: palette.mini),
                  ),
                  const ThemeToggle(),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 880;
                  final body = ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: _Body(
                      phase: _phase,
                      progress: _progress,
                      totalGb: _totalGb,
                      onDownload: _start,
                      onPause: _pause,
                      onResume: _resume,
                    ),
                  );
                  if (wide) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(56, 0, 56, 48),
                      child: Align(
                        alignment: const Alignment(-1, 0.1),
                        child: body,
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 28),
                    child: Align(alignment: Alignment.topLeft, child: body),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.phase,
    required this.progress,
    required this.totalGb,
    required this.onDownload,
    required this.onPause,
    required this.onResume,
  });

  final _InstallPhase phase;
  final Animation<double> progress;
  final double totalGb;
  final VoidCallback onDownload;
  final VoidCallback onPause;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Use Frontal offline',
          style: palette.display.copyWith(fontSize: 30),
        ),
        const SizedBox(height: 12),
        Text(
          'Download a file to this device. Then you can chat with no internet.',
          style: palette.body.copyWith(color: palette.inkMuted),
        ),
        const SizedBox(height: 36),
        Text('Your device', style: palette.micro),
        const SizedBox(height: 6),
        Text('Linux desktop · about 8 GB RAM', style: palette.title),
        const SizedBox(height: 20),
        const Hairline(),
        const SizedBox(height: 20),
        Text('Best fit', style: palette.micro),
        const SizedBox(height: 6),
        Text('Qwen 2.5 3B Q4_K_M', style: palette.title),
        const SizedBox(height: 4),
        Text(
          '1.8 GB. This device can run it.',
          style: palette.small.copyWith(color: palette.inkMuted),
        ),
        const SizedBox(height: 32),
        if (phase == _InstallPhase.idle)
          AppButton(
            label: 'Download',
            onTap: onDownload,
            leading: AppIcon(
              AppGlyph.download,
              size: 14,
              color: palette.inverseInk,
            ),
          )
        else
          _Progress(
            phase: phase,
            progress: progress,
            totalGb: totalGb,
            onPause: onPause,
            onResume: onResume,
          ),
        const SizedBox(height: 28),
        Text('You can skip this and download later.', style: palette.mini),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({
    required this.phase,
    required this.progress,
    required this.totalGb,
    required this.onPause,
    required this.onResume,
  });

  final _InstallPhase phase;
  final Animation<double> progress;
  final double totalGb;
  final VoidCallback onPause;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final t = progress.value.clamp(0.0, 1.0);
        final loaded = (t * totalGb);
        final status = switch (phase) {
          _InstallPhase.paused => 'Paused',
          _InstallPhase.done => 'Ready',
          _ => 'Downloading',
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(status, style: palette.label),
            const SizedBox(height: 8),
            Text(
              phase == _InstallPhase.done
                  ? '${totalGb.toStringAsFixed(1)} GB on this device'
                  : '${loaded.toStringAsFixed(1)} GB of ${totalGb.toStringAsFixed(1)} GB',
              style: palette.mini,
            ),
            const SizedBox(height: 12),
            _Bar(value: t),
            const SizedBox(height: 16),
            if (phase == _InstallPhase.downloading)
              AppButton(
                label: 'Pause',
                onTap: onPause,
                variant: AppButtonVariant.outline,
                leading: AppIcon(AppGlyph.pause, size: 14, color: palette.ink),
              )
            else if (phase == _InstallPhase.paused)
              AppButton(
                label: 'Resume',
                onTap: onResume,
                leading: AppIcon(
                  AppGlyph.download,
                  size: 14,
                  color: palette.inverseInk,
                ),
              )
            else
              Row(
                children: [
                  AppIcon(AppGlyph.check, size: 14, color: palette.ok),
                  const SizedBox(width: 8),
                  Text(
                    'Opening chat',
                    style: palette.mini.copyWith(color: palette.ok),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      height: 2,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(color: palette.surface),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0),
            child: ColoredBox(
              color: palette.ink,
              child: const SizedBox(height: 2, width: double.infinity),
            ),
          ),
        ),
      ),
    );
  }
}
