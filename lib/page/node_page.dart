import 'package:fils_link/package/data.dart';
import 'package:fils_link/package/node_data.dart';
import 'package:fils_link/page/sector_page.dart';
import 'package:fils_link/theme/app_theme.dart';
import 'package:fils_link/theme/app_widgets.dart';
import 'package:fils_link/tool/node_state_controller.dart';
import 'package:fils_link/tool/void_future_builder.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class NodePage extends StatefulWidget {
  const NodePage({super.key});

  @override
  State<NodePage> createState() => _NodePageState();
}

class _NodePageState extends State<NodePage> {
  final NodeStateController _nodeStateController =
      Get.put(NodeStateController(currentIndex: 0));

  final PageController _pageController = PageController(initialPage: 0);
  final RxInt _currentPage = 0.obs;

  final List _title = [
    '节点',
    '余额',
    '算力',
    '收益',
  ];

  final List _blockTitle = [
    '高度',
    '节点',
    '时间',
  ];

  final List _list = [
    '节点列表',
    '孤块列表',
  ];

  // 键盘弹出、旋转屏幕等都会触发 build，请求放在 build 里会反复重新加载整页。
  late final Future<void> _totalFuture =
      _nodeStateController.fetchTotalNodeData();
  late final Future<void> _nodeFuture = _nodeStateController.fetchNodeData();
  late final Future<void> _blockFuture =
      _nodeStateController.fetchNodeBlockData();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.only(top: top + 8, left: 16, right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSectionTitle('节点算力'),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: MetricCard(
                  icon: Icons.dns_outlined,
                  title: '总算力',
                  unit: 'PiB',
                  value: VoidFutureBuilder(
                    future: _totalFuture,
                    builder: (context) {
                      return Obx(
                        () => Text(
                          _nodeStateController.totalNodeData['qualityAdjPower'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyles.metric,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricCard(
                  svgAsset: 'assets/icons/node_5.svg',
                  title: '24h增量',
                  value: VoidFutureBuilder(
                    future: _totalFuture,
                    builder: (context) {
                      return Obx(() {
                        final raw = _nodeStateController
                            .totalNodeData['qualityAdjPowerDelta24H'];
                        final up = double.parse(raw) >= 0;
                        final unit = _nodeStateController
                            .totalNodeData['powerDeltaUnit'];
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            TrendMark(
                              up: up,
                              asset: 'assets/icons/node_6.svg',
                              size: 18,
                            ),
                            Text(
                              raw,
                              maxLines: 1,
                              style: AppStyles.metric.copyWith(
                                fontSize: 22,
                                color: up
                                    ? AppColors.positive
                                    : AppColors.negative,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: Text('$unit', style: AppStyles.unit),
                            ),
                          ],
                        );
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Obx(
            () => Row(
              children: _list.map((e) {
                final selected = _currentPage.value == _list.indexOf(e);
                return InkWell(
                  onTap: () {
                    final index = _list.indexOf(e);
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                    _currentPage.value = index;
                    _nodeStateController.currentIndex = index;
                  },
                  child: AnimatedContainer(
                    width: selected
                        ? MediaQuery.sizeOf(context).width / 2.5
                        : MediaQuery.sizeOf(context).width / 4,
                    height: 44,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary
                          : AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    duration: const Duration(milliseconds: 300),
                    child: Center(
                      child: Text(
                        e,
                        style: TextStyle(
                          color: selected ? Colors.white : AppColors.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                _currentPage.value = index;
                _nodeStateController.currentIndex = index;
              },
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      child: Row(
                        children: _title.map((e) {
                          return Expanded(
                            child: Text(
                              e,
                              style: AppStyles.caption.copyWith(fontSize: 13),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Expanded(
                      child: VoidFutureBuilder(
                        future: _nodeFuture,
                        builder: (context) {
                          return Obx(
                            () => ListView(
                              padding: EdgeInsets.only(
                                bottom: AppInsets.tabBarHeight(context) + 12,
                              ),
                              children:
                                  _nodeStateController.nodeData.map((e) {
                                return Container(
                                  width: double.infinity,
                                  height: 108,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: AppDecorations.card,
                                  child: Row(
                                    children: [
                                      Expanded(child: _nodeIdentity(context, e)),
                                      Expanded(child: _nodeBalances(e)),
                                      Expanded(child: _nodePower(context, e)),
                                      Expanded(child: _nodeRewards(e)),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      child: Row(
                        children: _blockTitle.map((e) {
                          return Expanded(
                            child: Text(
                              e,
                              textAlign: TextAlign.center,
                              style: AppStyles.caption.copyWith(fontSize: 13),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Expanded(
                      child: VoidFutureBuilder(
                        future: _blockFuture,
                        builder: (context) {
                          return Obx(
                            () => ListView(
                              padding: EdgeInsets.only(
                                bottom: AppInsets.tabBarHeight(context) + 12,
                              ),
                              children:
                                  _nodeStateController.blockData.map((e) {
                                return Container(
                                  width: double.infinity,
                                  height: 64,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: AppDecorations.card,
                                  child: Row(
                                    children: [
                                      'height',
                                      'node',
                                      'blockTime',
                                    ].map((i) {
                                      if (i == 'blockTime') {
                                        return Expanded(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                e[i].substring(0, 10),
                                                style: const TextStyle(
                                                  color: AppColors.textPrimary,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              Text(
                                                e[i].substring(11),
                                                style: const TextStyle(
                                                  color: AppColors.textPrimary,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }
                                      return Expanded(
                                        child: Text(
                                          e[i].toString(),
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 14,
                                            fontWeight: i == 'height'
                                                ? FontWeight.w700
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _nodeIdentity(BuildContext context, dynamic e) {
    final hasUrl = e['url'] != null && e['url'].toString().isNotEmpty;
    final online = e['syncStatus'] == true;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            if (hasUrl) {
              launchUrl(
                Uri.parse(e['url']),
                mode: LaunchMode.externalApplication,
              );
            }
          },
          child: Text(
            e['node'],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: hasUrl ? AppColors.primary : AppColors.textPrimary,
              decoration: hasUrl ? TextDecoration.underline : null,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        InkWell(
          onTap: () => _editNodeName(e),
          child: Row(
            children: [
              Flexible(
                child: Text(
                  e['title'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.edit_outlined,
                size: 14,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
        Row(
          children: [
            Icon(
              Icons.circle,
              size: 8,
              color: online ? AppColors.positive : AppColors.negative,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                online ? e['height'].toString() : '断开监控',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: online ? AppColors.positive : AppColors.negative,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _nodeBalances(dynamic e) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: ['availableBalance', 'balance'].map((i) {
        return Text(
          '${e[i]}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
        );
      }).toList(),
    );
  }

  Widget _nodePower(BuildContext context, dynamic e) {
    const keys = ['qualityAdjPower', 'qualityAdjPowerDelta24h'];
    const units = ['powerUnit', 'powerDeltaUnit'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ...keys.map((i) {
          final unit = e[units[keys.indexOf(i)]];
          return Text(
            '${e[i]} $unit',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
          );
        }),
        InkWell(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (context) {
                return ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppMetrics.radius),
                  ),
                  child: SizedBox(
                    height: MediaQuery.sizeOf(context).height -
                        MediaQuery.paddingOf(context).top -
                        60,
                    child: SectorPage(nodeName: e['node']),
                  ),
                );
              },
            );
          },
          child: const Text(
            '扇区详情',
            style: TextStyle(color: AppColors.primary, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _nodeRewards(dynamic e) {
    const keys = ['miningEfficiency', 'rewardValue'];
    const units = ['FIL/PiB', 'FIL'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: keys.map((i) {
        return Text(
          '${e[i]} ${units[keys.indexOf(i)]}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
        );
      }).toList(),
    );
  }

  Future<void> _editNodeName(dynamic e) async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => _EditNodeTitleDialog(
        id: e['id'].toString(),
        initialTitle: e['title']?.toString() ?? '',
      ),
    );
    if (title == null || !mounted) return;
    e['title'] = title;
    _nodeStateController.nodeData.refresh();
    Get.snackbar('提示', '修改成功');
  }
}

/// 修改节点备注名。成功时返回新名称，取消或失败返回 null。
class _EditNodeTitleDialog extends StatefulWidget {
  const _EditNodeTitleDialog({required this.id, required this.initialTitle});

  final String id;
  final String initialTitle;

  @override
  State<_EditNodeTitleDialog> createState() => _EditNodeTitleDialogState();
}

class _EditNodeTitleDialogState extends State<_EditNodeTitleDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialTitle);
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final title = _controller.text.trim();
    if (title == widget.initialTitle) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _saving = true);
    final ok = await NodeData.changeNodeName(Data.nodeNameUrl, widget.id, title);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(title);
    } else {
      setState(() => _saving = false);
      Get.snackbar('提示', '修改失败');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        '修改节点名称',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          enabled: !_saving,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          decoration: const InputDecoration(
            hintText: '请输入节点名称',
            filled: true,
            fillColor: AppColors.pageBackground,
            border: OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '请输入节点名称';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('确定'),
        ),
      ],
    );
  }
}
