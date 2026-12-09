import 'dart:async';

import 'package:fils_link/page/setting_page.dart';
import 'package:fils_link/theme/app_theme.dart';
import 'package:fils_link/theme/app_widgets.dart';
import 'package:fils_link/tool/asset_state_controller.dart';
import 'package:fils_link/tool/void_future_builder.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../package/save_data.dart';

class _BalanceItem {
  const _BalanceItem({
    required this.icon,
    required this.keyName,
    required this.title,
    required this.color,
  });

  final IconData icon;
  final String keyName;
  final String title;
  final Color color;
}

class AssetPage extends StatefulWidget {
  const AssetPage({super.key});

  @override
  State<AssetPage> createState() => _AssetPageState();
}

class _AssetPageState extends State<AssetPage> {
  Future<String?>? _userFuture;

  final AssetStateController _assetStateController =
      Get.put(AssetStateController());

  final RxString _username = ''.obs;

  static const _balances = [
    _BalanceItem(
      icon: Icons.lock_outline,
      keyName: 'sectorPledgeBalance',
      title: '扇区抵押',
      color: AppColors.negative,
    ),
    _BalanceItem(
      icon: Icons.inventory_2_outlined,
      keyName: 'vestingFunds',
      title: '存储锁仓',
      color: AppColors.primary,
    ),
    _BalanceItem(
      icon: Icons.account_balance_wallet_outlined,
      keyName: 'availableBalance',
      title: '可用余额',
      color: AppColors.positive,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _userFuture = SaveData.getUserInfo();

    _userFuture!.then((value) {
      if (value != null && mounted) {
        _username.value = value;
      }
    });
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppMetrics.radius),
          ),
          child: SizedBox(
            height: MediaQuery.of(context).size.height -
                MediaQuery.of(context).padding.top -
                60,
            child: const SettingPage(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppInsets.tabPage(context),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Obx(
                  () => Text(
                    'Hi, ${_username.value}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Material(
                color: AppColors.iconBadge,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _openSettings,
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.settings_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const AppSectionTitle('资产估值'),
        const SizedBox(height: 12),
        VoidFutureBuilder(
          future: _assetStateController.fetchAssetData(),
          builder: (context) {
            return Obx(() {
              final totalRewards24H = (double.parse(
                        _assetStateController.assetData['totalRewards24H']) *
                      double.parse(
                          _assetStateController.assetData['newlyPrice']))
                  .toStringAsFixed(2);

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: MetricCard(
                      icon: Icons.account_balance_wallet_outlined,
                      title: '总资产',
                      value: Text(
                        '\$${(double.parse(_assetStateController.assetData['balance']) * double.parse(_assetStateController.assetData['newlyPrice'])).toStringAsFixed(2)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.metric.copyWith(fontSize: 22),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MetricCard(
                      icon: Icons.trending_up,
                      title: '24h新增',
                      value: _changeValue(totalRewards24H),
                    ),
                  ),
                ],
              );
            });
          },
        ),
        const SizedBox(height: 24),
        const AppSectionTitle('资产详情'),
        const SizedBox(height: 12),
        VoidFutureBuilder(
          future: _assetStateController.fetchAssetData(),
          builder: (context) {
            return Obx(
              () => Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
                decoration: AppDecorations.card,
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: MediaQuery.of(context).size.height / 3.5,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          PieChart(
                            PieChartData(
                              sectionsSpace: 5,
                              sections: [
                                for (final item in _balances)
                                  PieChartSectionData(
                                    radius: 15,
                                    value: double.parse(_assetStateController
                                        .assetData[item.keyName]),
                                    color: item.color,
                                    showTitle: false,
                                  ),
                              ],
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    double.parse(_assetStateController
                                            .assetData['balance'])
                                        .toStringAsFixed(2),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 4),
                                    child: Text('FIL', style: AppStyles.unit),
                                  ),
                                ],
                              ),
                              const Text('账户余额', style: AppStyles.caption),
                            ],
                          ),
                        ],
                      ),
                    ),
                    for (final item in _balances) _balanceRow(item),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        const AppSectionTitle('24h出块'),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height / 3,
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          decoration: AppDecorations.card,
          child: VoidFutureBuilder(
            future: _assetStateController.fetchBlockData(),
            builder: (context) {
              RxList dataX = [].obs;
              RxList dataY = [].obs;
              RxDouble maxY = 0.0.obs;

              for (var element in _assetStateController.blockData) {
                dataX.add(element['heightTimeStr']);
                dataY.add(element['blocksGrowth'].toDouble());
              }

              maxY.value = dataY.reduce(
                  (value, element) => value > element ? value : element);

              return Obx(
                () => BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    minY: 0,
                    maxY: maxY.value + 1,
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (BarChartGroupData group) =>
                            Colors.transparent,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          return BarTooltipItem(
                            '${dataX[group.x.toInt()]}\n${rod.toY}',
                            const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            if (value.toInt() % 6 != 0 && value.toInt() != 23) {
                              return const SizedBox.shrink();
                            }
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              space: 16,
                              child: Text(
                                dataX[value.toInt()],
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          },
                          reservedSize: 42,
                        ),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barGroups: List.generate(dataY.length, (index) {
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: dataY[index],
                            color: AppColors.primary,
                            width: 10,
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _changeValue(String totalRewards24H) {
    final up = double.parse(totalRewards24H) >= 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TrendMark(
          up: up,
          asset: 'assets/icons/node_6.svg',
          size: 18,
        ),
        Text(
          '\$$totalRewards24H',
          maxLines: 1,
          style: AppStyles.metric.copyWith(
            fontSize: 22,
            color: up ? AppColors.positive : AppColors.negative,
          ),
        ),
      ],
    );
  }

  Widget _balanceRow(_BalanceItem item) {
    final amount =
        double.parse(_assetStateController.assetData[item.keyName]);
    final balance = double.parse(_assetStateController.assetData['balance']);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Row(
        children: [
          Icon(item.icon, color: item.color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Text(item.title, style: AppStyles.caption.copyWith(fontSize: 15)),
                    const Spacer(),
                    Text(
                      amount.toStringAsFixed(2),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text('FIL', style: AppStyles.unit),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: amount / balance,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(2.5),
                  backgroundColor: AppColors.divider,
                  valueColor: AlwaysStoppedAnimation<Color>(item.color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
