# feature_guide_usage_demo

一个基于 Flutter 的“新功能锚点引导”示例项目。

项目演示了如何在页面中高亮某个新模块，并通过蒙层、镂空区域和提示卡片引导用户了解新增能力。同时支持默认样式和完全自定义提示内容，并通过 `shared_preferences` 按“版本 + 功能点”记录是否已展示。

## 效果图

![展示图](assets/images/feature_guide_usage_demo.gif)

## 核心能力

- 按 `releaseTag + featureId` 控制同一功能点在同一版本只展示一次
- 通过 `GlobalKey` 锚定任意 Widget，并对目标区域做镂空高亮
- 内置默认提示卡片，支持标题、描述、确认按钮和动作按钮
- 支持 `HsNewFeatureGuideStyle` 自定义蒙层、边框、卡片和按钮样式
- 支持 `guideWidgetBuilder` 完全自定义引导内容
- 提供重置记录能力，便于调试和重复演示

本项目提供了一个完整的演示页面，启动后会进入 `FeatureGuideUsagePage`，默认在首帧结束后尝试展示一次新功能引导。

## Demo 页面行为

- 首次进入页面时，会自动对“快捷反馈（新）”模块展示引导
- 点击“手动触发引导”可再次尝试展示默认引导
- 点击“自定义引导样式”可展示使用 `guideWidgetBuilder` 构建的自定义卡片
- 点击“重置引导记录”会清除当前 Demo 使用的本地展示记录，便于重复测试

## 目录结构

```text
lib/
  main.dart                                  应用入口
  src/pages/feature_guide_usage_page.dart    Demo 页面
  src/widgets/hs_new_feature_guide.dart      引导组件、蒙层、路由与状态管理
  src/models/hs_new_feature_guide_style.dart 样式配置模型
  src/utils/hs_storage_util.dart             shared_preferences 封装
test/
  widget_test.dart                           Demo 冒烟测试
assets/images/
  feature_guide_usage_demo.gif               README 展示动图
```

## 接入方式

### 1. 给目标组件绑定锚点

```dart
final GlobalKey _newBlockKey = GlobalKey();

HsFeatureGuideTarget(
  targetKey: _newBlockKey,
  child: YourNewWidget(),
)
```

`HsFeatureGuideTarget` 的作用很简单，就是把 `GlobalKey` 绑定到需要被高亮的新功能区域上，供引导弹层计算屏幕位置。

### 2. 在首帧结束后尝试展示引导

```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    showHsNewFeatureGuideIfNeeded(
      context: context,
      targetKey: _newBlockKey,
      releaseTag: '2.6.0',
      featureId: 'home_quick_report_block',
      title: '新增：快捷反馈入口',
      description: '我们在首页新增了“快捷反馈”模块，问题可直接附带截图提交。',
      confirmText: '知道了',
      actionText: '去体验',
    );
  });
}
```

推荐在首帧结束后调用 `showHsNewFeatureGuideIfNeeded`，因为它依赖目标组件已经完成布局，才能正确计算高亮区域。

### 3. 处理用户操作

```dart
await showHsNewFeatureGuideIfNeeded(
  context: context,
  targetKey: _newBlockKey,
  releaseTag: '2.6.0',
  featureId: 'home_quick_report_block',
  title: '新增：快捷反馈入口',
  description: '我们在首页新增了“快捷反馈”模块，问题可直接附带截图提交。',
  onAction: () {
    // 点击动作按钮后的业务逻辑
  },
  onDismiss: () {
    // 点击确认按钮或蒙层关闭后的业务逻辑
  },
);
```

`showHsNewFeatureGuideIfNeeded` 返回 `Future<bool>`：

- `true`：本次实际展示了引导
- `false`：未展示，常见原因包括已经展示过、`releaseTag` / `featureId` 为空，或目标组件尚未完成布局

## 核心 API

### `showHsNewFeatureGuideIfNeeded`

主要参数含义如下：

- `context`：当前页面上下文
- `targetKey`：被高亮目标的 `GlobalKey`
- `releaseTag`：版本标识，例如 `2.6.0`
- `featureId`：功能点唯一标识，例如 `home_quick_report_block`
- `title` / `description`：默认卡片展示文案
- `confirmText`：确认按钮文案，默认是 `我知道了`
- `actionText`：动作按钮文案，不传则不展示动作按钮
- `style`：默认卡片和高亮区域样式
- `guideWidgetBuilder`：完全自定义卡片内容
- `onAction`：点击动作按钮后的回调
- `onDismiss`：点击确认按钮或蒙层关闭后的回调

### `HsNewFeatureGuideStyle`

可以用来调整默认卡片和高亮区域视觉效果：

```dart
const HsNewFeatureGuideStyle(
  maskColor: Color(0xB3000000),
  highlightPadding: 8,
  highlightRadius: 12,
  highlightBorderColor: Colors.white,
  highlightBorderWidth: 2,
  cardMaxWidth: 320,
  tooltipSpacing: 12,
)
```

如果只是想改视觉风格，优先使用 `style`；如果需要改卡片结构，再使用 `guideWidgetBuilder`。

### `guideWidgetBuilder`

当默认卡片不够用时，可以完全接管提示内容：

```dart
guideWidgetBuilder: (context, onConfirm, onAction) {
  return Container(
    padding: const EdgeInsets.all(14),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('这是完全自定义内容'),
        TextButton(onPressed: onConfirm, child: const Text('稍后再看')),
        FilledButton(onPressed: onAction, child: const Text('立即打开')),
      ],
    ),
  );
},
```

这里传入的 `onConfirm` 和 `onAction` 已经包含了关闭引导的逻辑，直接复用即可。

## 展示记录机制

展示记录由 `HsNewFeatureGuideManager` 管理，底层使用 `HsStorageUtil` 对 `shared_preferences` 做了一层封装。

- 存储 key 格式：`hs_new_feature_guide_seen::<releaseTag>::<featureId>`
- 当引导关闭后，无论是点击确认按钮、动作按钮，还是点击蒙层关闭，都会被标记为“本版本该功能点已展示”
- 如需重新展示，可调用：

```dart
await HsNewFeatureGuideManager.reset(
  releaseTag: '2.6.0',
  featureId: 'home_quick_report_block',
);
```

这种设计适合“新功能告知”类场景，不适合必须强制完成的教学流程。

## 弹层定位规则

当前实现的定位逻辑比较直接：

- 优先把提示卡片放在目标区域下方
- 如果下方安全区域空间不足约 `180` 像素，则回退到目标区域上方
- 卡片宽度会在屏幕可用宽度和 `cardMaxWidth` 之间取较小值

这套逻辑对常见首页模块、入口卡片和按钮提示已经足够；如果要支持更复杂的箭头、吸附或多步骤串联，需要继续扩展。

## 使用注意事项

- 目标组件必须已经完成布局，否则无法解析目标区域，函数会直接返回 `false`
- 当前实现是一种“单次、单锚点”的引导方式，不包含多步骤串联、队列调度和跨页面跳转恢复
- `guideWidgetBuilder` 只接管提示卡片，不会替换蒙层和高亮区域
- 代码里保留了 `barrierDismissible` 参数，但当前页面内部还有一层全屏点击关闭逻辑，因此蒙层点击仍会关闭引导；如果你需要严格禁止蒙层关闭，需要继续调整 `_HsNewFeatureGuideOverlay` 的手势处理

本仓库已经补上与当前 Demo 一致的 Widget 测试，可用于校验首屏自动展示引导和关闭后的页面状态。
