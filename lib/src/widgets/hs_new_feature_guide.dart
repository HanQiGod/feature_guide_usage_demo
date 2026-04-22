import 'dart:math' as math;

import 'package:feature_guide_usage_demo/src/utils/hs_storage_util.dart';
import 'package:flutter/material.dart';

import '../models/hs_new_feature_guide_style.dart';


// 使用例子：
// final GlobalKey _newBlockKey = GlobalKey();
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       showHsNewFeatureGuideIfNeeded(
//         context: context,
//         targetKey: _newBlockKey,
//         releaseTag: '2.6.0',
//         featureId: 'home_quick_report_custom',
//         title: '占位标题',
//         description: '占位描述',
//         guideWidgetBuilder: (context, onConfirm, onAction) {
//           return Container(
//             padding: const EdgeInsets.all(12),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const Text('这是自定义引导内容'),
//                 TextButton(onPressed: onConfirm, child: const Text('关闭')),
//                 FilledButton(onPressed: onAction, child: const Text('去体验')),
//               ],
//             ),
//           );
//         },
//         onAction: () {
//           // 点击 onAction 触发
//         },
//         onDismiss: () {
//           // 点击蒙层/确认关闭触发
//         },
//       );
//     });
//   }
//
//   Widget build(BuildContext context) {
//     return HsFeatureGuideTarget(
//       targetKey: _newBlockKey,
//       child: YourNewBlockWidget(),
//     );
//   }

/// 自定义引导内容构建器。
///
/// - [onConfirm]：关闭引导并视为“已知晓”。
/// - [onAction]：关闭引导并触发 `showHsNewFeatureGuideIfNeeded` 的 [onAction] 回调。
typedef HsNewFeatureGuideWidgetBuilder = Widget Function(
  BuildContext context,
  VoidCallback onConfirm,
  VoidCallback onAction,
);

/// 引导关闭结果。
enum HsNewFeatureGuideResult {
  /// 用户点击“知道了”/点击蒙层关闭。
  confirm,

  /// 用户点击“去体验”等动作按钮关闭。
  action,
}

/// 目标区域包裹组件，用于给“新增的小块内容”绑定锚点。
class HsFeatureGuideTarget extends StatelessWidget {
  const HsFeatureGuideTarget({
    super.key,
    required this.targetKey,
    required this.child,
  });

  final GlobalKey targetKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: targetKey,
      child: child,
    );
  }
}

/// 新功能引导展示记录管理器。
class HsNewFeatureGuideManager {
  HsNewFeatureGuideManager._();

  static const String _prefix = 'hs_new_feature_guide_seen';

  static String buildStorageKey({
    required String releaseTag,
    required String featureId,
  }) {
    return '$_prefix::${releaseTag.trim()}::${featureId.trim()}';
  }

  static Future<bool> hasShown({
    required String releaseTag,
    required String featureId,
  }) async {
    final String key = buildStorageKey(
      releaseTag: releaseTag,
      featureId: featureId,
    );
    return await HsStorageUtil().getBool(key, defaultValue: false) ?? false;
  }

  static Future<void> markShown({
    required String releaseTag,
    required String featureId,
  }) async {
    final String key = buildStorageKey(
      releaseTag: releaseTag,
      featureId: featureId,
    );
    await HsStorageUtil().setBool(key, true);
  }

  static Future<void> reset({
    required String releaseTag,
    required String featureId,
  }) async {
    final String key = buildStorageKey(
      releaseTag: releaseTag,
      featureId: featureId,
    );
    await HsStorageUtil().remove(key);
  }
}

/// 仅在“当前版本 + 功能点”未提示过时展示引导。
///
/// 典型用法：
/// 1. 给新模块包裹 [HsFeatureGuideTarget] 并传入 [GlobalKey]。
/// 2. 页面 `initState` 的首帧中调用本方法。
Future<bool> showHsNewFeatureGuideIfNeeded({
  required BuildContext context,
  required GlobalKey targetKey,
  required String releaseTag,
  required String featureId,
  required String title,
  required String description,
  String confirmText = '我知道了',
  String? actionText,
  bool barrierDismissible = true,
  HsNewFeatureGuideStyle style = const HsNewFeatureGuideStyle(),
  HsNewFeatureGuideWidgetBuilder? guideWidgetBuilder,
  VoidCallback? onAction,
  VoidCallback? onDismiss,
}) async {
  if (releaseTag.trim().isEmpty || featureId.trim().isEmpty) {
    return false;
  }
  final NavigatorState navigator = Navigator.of(context, rootNavigator: true);

  final bool hasShown = await HsNewFeatureGuideManager.hasShown(
    releaseTag: releaseTag,
    featureId: featureId,
  );
  if (hasShown) {
    return false;
  }

  await Future<void>.delayed(Duration.zero);

  final Rect? targetRect = _resolveTargetRect(
    targetKey: targetKey,
  );
  if (targetRect == null) {
    return false;
  }

  final HsNewFeatureGuideResult? result =
      await navigator.push<HsNewFeatureGuideResult>(
    RawDialogRoute<HsNewFeatureGuideResult>(
      barrierDismissible: barrierDismissible,
      barrierLabel: '新功能引导',
      barrierColor: Colors.transparent,
      pageBuilder: (context, _, __) {
        return _HsNewFeatureGuideOverlay(
          targetRect: targetRect,
          title: title,
          description: description,
          confirmText: confirmText,
          actionText: actionText,
          style: style,
          guideWidgetBuilder: guideWidgetBuilder,
        );
      },
    ),
  );

  await HsNewFeatureGuideManager.markShown(
    releaseTag: releaseTag,
    featureId: featureId,
  );

  if (result == HsNewFeatureGuideResult.action) {
    onAction?.call();
  } else {
    onDismiss?.call();
  }

  return true;
}

Rect? _resolveTargetRect({
  required GlobalKey targetKey,
}) {
  final BuildContext? targetContext = targetKey.currentContext;
  if (targetContext == null) {
    return null;
  }

  final RenderObject? targetRenderObject = targetContext.findRenderObject();
  if (targetRenderObject is! RenderBox) {
    return null;
  }

  if (!targetRenderObject.hasSize) {
    return null;
  }

  final Offset topLeft = targetRenderObject.localToGlobal(Offset.zero);

  return topLeft & targetRenderObject.size;
}

class _HsNewFeatureGuideOverlay extends StatelessWidget {
  const _HsNewFeatureGuideOverlay({
    required this.targetRect,
    required this.title,
    required this.description,
    required this.confirmText,
    required this.actionText,
    required this.style,
    required this.guideWidgetBuilder,
  });

  final Rect targetRect;
  final String title;
  final String description;
  final String confirmText;
  final String? actionText;
  final HsNewFeatureGuideStyle style;
  final HsNewFeatureGuideWidgetBuilder? guideWidgetBuilder;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final Size size = constraints.biggest;
          final _TooltipPosition tooltipPosition = _computeTooltipPosition(
            context: context,
            size: size,
            targetRect: targetRect,
            maxCardWidth: style.cardMaxWidth,
            tooltipSpacing: style.tooltipSpacing,
          );

          return Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    _onConfirm(context);
                  },
                  child: CustomPaint(
                    painter: _GuideMaskPainter(
                      targetRect: targetRect,
                      style: style,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: targetRect.left - style.highlightPadding,
                top: targetRect.top - style.highlightPadding,
                width: targetRect.width + style.highlightPadding * 2,
                height: targetRect.height + style.highlightPadding * 2,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(style.highlightRadius),
                      border: Border.all(
                        color: style.highlightBorderColor,
                        width: style.highlightBorderWidth,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: tooltipPosition.left,
                top: tooltipPosition.top,
                width: tooltipPosition.width,
                child: guideWidgetBuilder?.call(
                      context,
                      () => _onConfirm(context),
                      () => _onAction(context),
                    ) ??
                    _GuideCard(
                      title: title,
                      description: description,
                      confirmText: confirmText,
                      actionText: actionText,
                      style: style,
                      onConfirm: () => _onConfirm(context),
                      onAction: () => _onAction(context),
                    ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onConfirm(BuildContext context) {
    Navigator.of(context).maybePop(HsNewFeatureGuideResult.confirm);
  }

  void _onAction(BuildContext context) {
    Navigator.of(context).maybePop(HsNewFeatureGuideResult.action);
  }

  _TooltipPosition _computeTooltipPosition({
    required BuildContext context,
    required Size size,
    required Rect targetRect,
    required double maxCardWidth,
    required double tooltipSpacing,
  }) {
    const double horizontalMargin = 16;
    final MediaQueryData mq = MediaQuery.of(context);
    final double safeTop = mq.padding.top + 8;
    final double safeBottom = mq.padding.bottom + 8;
    final double width =
        math.min(maxCardWidth, size.width - horizontalMargin * 2);

    final double unclampedLeft = targetRect.center.dx - width / 2;
    final double left = unclampedLeft.clamp(
      horizontalMargin,
      size.width - width - horizontalMargin,
    );

    final double belowSpace = size.height - targetRect.bottom - safeBottom;
    final bool showBelow = belowSpace >= 180;

    if (showBelow) {
      final double top = (targetRect.bottom + tooltipSpacing).clamp(
        safeTop,
        size.height - safeBottom - 120,
      );
      return _TooltipPosition(left: left, top: top, width: width);
    }

    final double fallbackTop = math.max(
      safeTop,
      targetRect.top - tooltipSpacing - 150,
    );
    return _TooltipPosition(left: left, top: fallbackTop, width: width);
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.title,
    required this.description,
    required this.confirmText,
    required this.actionText,
    required this.style,
    required this.onConfirm,
    required this.onAction,
  });

  final String title;
  final String description;
  final String confirmText;
  final String? actionText;
  final HsNewFeatureGuideStyle style;
  final VoidCallback onConfirm;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: style.cardPadding,
      decoration: BoxDecoration(
        color: style.cardBackgroundColor,
        borderRadius: style.cardRadius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: style.titleStyle),
          const SizedBox(height: 8),
          Text(description, style: style.descriptionStyle),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: style.primaryButtonStyle,
                  onPressed: onConfirm,
                  child: Text(confirmText),
                ),
              ),
              if (actionText != null && actionText!.trim().isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: style.secondaryButtonStyle,
                    onPressed: onAction,
                    child: Text(actionText!),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TooltipPosition {
  const _TooltipPosition({
    required this.left,
    required this.top,
    required this.width,
  });

  final double left;
  final double top;
  final double width;
}

class _GuideMaskPainter extends CustomPainter {
  const _GuideMaskPainter({
    required this.targetRect,
    required this.style,
  });

  final Rect targetRect;
  final HsNewFeatureGuideStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint maskPaint = Paint()
      ..color = style.maskColor
      ..style = PaintingStyle.fill;

    final Rect expandedRect = targetRect.inflate(style.highlightPadding);
    final RRect holeRRect = RRect.fromRectAndRadius(
      expandedRect,
      Radius.circular(style.highlightRadius),
    );

    final Path fullPath = Path()..addRect(Offset.zero & size);
    final Path holePath = Path()..addRRect(holeRRect);

    final Path result = Path.combine(
      PathOperation.difference,
      fullPath,
      holePath,
    );

    canvas.drawPath(result, maskPaint);
  }

  @override
  bool shouldRepaint(covariant _GuideMaskPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect || oldDelegate.style != style;
  }
}
