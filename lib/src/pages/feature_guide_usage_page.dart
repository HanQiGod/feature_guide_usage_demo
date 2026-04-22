import 'package:flutter/material.dart';

import '../widgets/hs_new_feature_guide.dart';

class FeatureGuideUsagePage extends StatefulWidget {
  const FeatureGuideUsagePage({super.key});

  @override
  State<FeatureGuideUsagePage> createState() => _FeatureGuideUsagePageState();
}

class _FeatureGuideUsagePageState extends State<FeatureGuideUsagePage> {
  final GlobalKey _newBlockKey = GlobalKey();
  String _hint = '首次进入会自动引导新模块';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showGuideIfNeeded();
    });
  }

  Future<void> _showGuideIfNeeded() async {
    await showHsNewFeatureGuideIfNeeded(
      context: context,
      targetKey: _newBlockKey,
      releaseTag: '2.6.0',
      featureId: 'home_quick_report_block',
      title: '新增：快捷反馈入口',
      description: '我们在首页新增了“快捷反馈”模块，问题可直接附带截图提交。',
      confirmText: '知道了',
      actionText: '去体验',
      onAction: () {
        if (!mounted) return;
        setState(() {
          _hint = '你点击了“去体验”';
        });
      },
      onDismiss: () {
        if (!mounted) return;
        setState(() {
          _hint = '引导已关闭，本版本不再展示';
        });
      },
    );
  }

  Future<void> _resetGuide() async {
    await HsNewFeatureGuideManager.reset(
      releaseTag: '2.6.0',
      featureId: 'home_quick_report_block',
    );
    await HsNewFeatureGuideManager.reset(
      releaseTag: '2.6.0',
      featureId: 'home_quick_report_custom',
    );

    if (!mounted) return;
    setState(() {
      _hint = '已重置引导记录，可再次触发';
    });
  }

  Future<void> _showCustomGuideIfNeeded() async {
    await showHsNewFeatureGuideIfNeeded(
      context: context,
      targetKey: _newBlockKey,
      releaseTag: '2.6.0',
      featureId: 'home_quick_report_custom',
      title: '占位标题',
      description: '占位描述',
      guideWidgetBuilder: (context, onConfirm, onAction) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '这是完全自定义内容',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '你可以放任意 Widget：图标、按钮、富文本、甚至小表单。',
                style: TextStyle(color: Color(0xFFD1D5DB), fontSize: 13),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onConfirm,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF6B7280)),
                      ),
                      child: const Text('稍后再看'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: onAction,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                      ),
                      child: const Text('立即打开'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      onAction: () {
        if (!mounted) return;
        setState(() {
          _hint = '自定义引导：点击了“立即打开”';
        });
      },
      onDismiss: () {
        if (!mounted) return;
        setState(() {
          _hint = '自定义引导：已关闭';
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('新功能引导（锚点）'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(_hint),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(
                onPressed: _showGuideIfNeeded,
                child: const Text('手动触发引导'),
              ),
              FilledButton.tonal(
                onPressed: _showCustomGuideIfNeeded,
                child: const Text('自定义引导样式'),
              ),
              OutlinedButton(
                onPressed: _resetGuide,
                child: const Text('重置引导记录'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildOldBlock(
            title: '待办事项',
            subtitle: '旧模块，展示历史任务处理进度',
            icon: Icons.task_alt_rounded,
          ),
          const SizedBox(height: 12),
          _buildOldBlock(
            title: '消息通知',
            subtitle: '旧模块，按时间展示系统通知',
            icon: Icons.notifications_rounded,
          ),
          const SizedBox(height: 12),
          HsFeatureGuideTarget(
            targetKey: _newBlockKey,
            child: _buildNewBlock(),
          ),
        ],
      ),
    );
  }

  Widget _buildOldBlock({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4B5563)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewBlock() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF93C5FD)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.feedback_rounded, color: Colors.white),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '快捷反馈（新）',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '新版本新增模块，可一键提交反馈并附带页面信息。',
                  style: TextStyle(color: Color(0xFF1D4ED8), fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
