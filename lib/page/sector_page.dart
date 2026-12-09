import 'package:fils_link/theme/app_theme.dart';
import 'package:fils_link/tool/sector_state_controller.dart';
import 'package:fils_link/tool/void_future_builder.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SectorPage extends StatefulWidget {
  final String nodeName;
  const SectorPage({super.key, required this.nodeName});

  @override
  State<SectorPage> createState() => _SectorPageState();
}

class _SectorPageState extends State<SectorPage> {
  late final SectorStateController _sectorStateController;
  late final Future<void> _sectorFuture;

  // 按节点名打 tag：未带 tag 时，若上一个弹窗的控制器还没删掉，Get.put 会直接复用它，
  // 显示的就是上一个节点的扇区。
  String get _tag => 'sector_${widget.nodeName}';

  @override
  void initState() {
    super.initState();
    _sectorStateController = Get.put(
      SectorStateController(nodeName: widget.nodeName),
      tag: _tag,
    );
    _sectorFuture = _sectorStateController.fetchSectorData();
  }

  @override
  void dispose() {
    Get.delete<SectorStateController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('扇区详情'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('完成'),
          ),
        ],
      ),
      backgroundColor: AppColors.pageBackground,
      body: VoidFutureBuilder(
        future: _sectorFuture,
        builder: (BuildContext context) {
          return Obx(
            () => ListView(
              padding: EdgeInsets.only(
                top: 12,
                left: 16,
                right: 16,
                bottom: MediaQuery.paddingOf(context).bottom + 20,
              ),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: AppDecorations.card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.iconBadge,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.pie_chart_outline,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _sectorStateController.sectorData['miner'],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _sectorStateController
                                      .sectorData['sector_size'],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppStyles.caption.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _sectorStateController.sectorData['sector_status'],
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 15,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        '到期日',
                        textAlign: TextAlign.center,
                        style: AppStyles.caption,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '扇区区间',
                        textAlign: TextAlign.center,
                        style: AppStyles.caption,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '算力',
                        textAlign: TextAlign.center,
                        style: AppStyles.caption,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ..._sectorStateController.sectorData['sectors'].map((e) {
                  return Container(
                    width: double.infinity,
                    height: 56,
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: AppDecorations.card,
                    child: Row(
                      children: ['day', 'fromTo', 'power'].map((i) {
                        return Expanded(
                          child: Text(
                            e[i],
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: i == 'power' ? 16 : 14,
                              fontWeight: i == 'power'
                                  ? FontWeight.w700
                                  : FontWeight.normal,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
