import 'package:fils_link/theme/app_theme.dart';
import 'package:fils_link/theme/app_widgets.dart';
import 'package:fils_link/tool/home_state_controller.dart';
import 'package:fils_link/tool/void_future_builder.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomeStateController _homeStateController =
      Get.put(HomeStateController());

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppInsets.tabPage(context),
      children: [
        Obx(
          () => _homeStateController.isAdmin.value
              ? const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 10, right: 4),
                  child: Text('高级管理', style: AppStyles.section),
                )
              : const SizedBox.shrink(),
        ),
        Obx(
          () => _homeStateController.isAdmin.value
              ? Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: AppDecorations.card,
                  child: Obx(() {
                    if (_homeStateController.deptList.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final deptList = _homeStateController.deptList;
                    final selectedDeptId =
                        _homeStateController.selectedDeptId.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...deptList.asMap().entries.map((entry) {
                          final int index = entry.key;
                          final dept = entry.value;
                          final int deptId = dept['deptId'];
                          final String deptName = dept['deptName'] ?? '';

                          return InkWell(
                            onTap: () =>
                                _homeStateController.selectDept(deptId),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                border: index < deptList.length - 1
                                    ? const Border(
                                        bottom: BorderSide(
                                          color: AppColors.divider,
                                        ),
                                      )
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      deptName,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  CupertinoSwitch(
                                    value: selectedDeptId == deptId,
                                    onChanged: (value) {
                                      if (value) {
                                        _homeStateController.selectDept(deptId);
                                      }
                                    },
                                    activeTrackColor: AppColors.primary,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  }),
                )
              : const SizedBox.shrink(),
        ),
        const AppSectionTitle('挖矿统计'),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 168,
          child: VoidFutureBuilder(
            future: _homeStateController.fetchHomeData(),
            builder: (context) {
              return Container(
                width: double.infinity,
                decoration: AppDecorations.hero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 16, left: 20, right: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '总算力',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'FIL',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Obx(
                              () => Text(
                                _homeStateController.homeData['qualityAdjPower'],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w700,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 4),
                            child: Text(
                              'PiB',
                              style: TextStyle(
                                color: Color(0xD9FFFFFF),
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Color(0x2EFFFFFF),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(AppMetrics.radius),
                          bottomRight: Radius.circular(AppMetrics.radius),
                        ),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 20),
                          SvgPicture.asset(
                            'assets/icons/home_2.svg',
                            width: 18,
                            height: 18,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Obx(
                            () => Text(
                              '节点数：${_homeStateController.homeData['nodesCount']}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        const AppSectionTitle('货币价格'),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _priceCard()),
            const SizedBox(width: 10),
            Expanded(child: _changeCard()),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _cnyCard()),
            const SizedBox(width: 10),
            Expanded(child: _volumeCard()),
          ],
        ),
        const SizedBox(height: 24),
        const AppSectionTitle('算力图表'),
        const SizedBox(height: 12),
        _powerChart(),
      ],
    );
  }

  Widget _priceCard() {
    return MetricCard(
      icon: Icons.payments_outlined,
      title: '价格',
      unit: 'USD',
      value: VoidFutureBuilder(
        future: _homeStateController.fetchFilPrice(),
        builder: (context) {
          return Obx(
            () => Text(
              _homeStateController.filPrice['newlyPrice'].toStringAsFixed(2),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppStyles.metric,
            ),
          );
        },
      ),
    );
  }

  Widget _changeCard() {
    return MetricCard(
      icon: Icons.trending_up,
      title: '24h涨跌',
      unit: '%',
      value: VoidFutureBuilder(
        future: _homeStateController.fetchFilPrice(),
        builder: (context) {
          return Obx(() {
            final change = _homeStateController.filPrice['percentChange'];
            final up = change > 0 || change == 0;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TrendMark(up: up, size: 20),
                Text(
                  change.toString(),
                  maxLines: 1,
                  style: AppStyles.metric.copyWith(
                    color: up ? AppColors.positive : AppColors.negative,
                  ),
                ),
              ],
            );
          });
        },
      ),
    );
  }

  Widget _cnyCard() {
    return MetricCard(
      icon: Icons.currency_exchange,
      title: r'$ 1 =',
      unit: 'CNY',
      value: VoidFutureBuilder(
        future: _homeStateController.fetchFilPrice(),
        builder: (context) {
          return Obx(
            () => Text(
              _homeStateController.filPrice['cnyRate'].toStringAsFixed(2),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppStyles.metric,
            ),
          );
        },
      ),
    );
  }

  Widget _volumeCard() {
    return MetricCard(
      icon: Icons.bar_chart,
      title: '24h成交',
      unit: 'CNY',
      value: VoidFutureBuilder(
        future: _homeStateController.fetchFilPrice(),
        builder: (context) {
          return Obx(
            () => Text(
              _homeStateController.filPrice['flowTotal'],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppStyles.metric,
            ),
          );
        },
      ),
    );
  }

  Widget _powerChart() {
    return Obx(
      () => Container(
        width: double.infinity,
        height: 320,
        padding: const EdgeInsets.fromLTRB(4, 16, 16, 12),
        decoration: AppDecorations.card,
        child: VoidFutureBuilder(
          future: _homeStateController.fetchCaptchaData(),
          builder: (context) {
            RxList dataX = [].obs;
            RxList dataY = [].obs;
            RxDouble maxY = 0.0.obs;

            for (var element in _homeStateController.captchaData) {
              dataX.add(element['x']);
              dataY.add(element['y'].toDouble());
            }

            maxY.value = dataY.reduce((value, element) {
              return value > element ? value : element;
            });

            return LineChart(
              LineChartData(
                gridData: FlGridData(
                  verticalInterval: 6,
                  getDrawingVerticalLine: (value) {
                    return const FlLine(
                      color: AppColors.divider,
                      strokeWidth: 0.5,
                    );
                  },
                  horizontalInterval: 25,
                  getDrawingHorizontalLine: (value) {
                    return const FlLine(
                      color: AppColors.divider,
                      strokeWidth: 0.5,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 6,
                      getTitlesWidget: (double value, TitleMeta meta) {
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
                      reservedSize: 40,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      reservedSize: 40,
                      interval: 25,
                      showTitles: true,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          space: 10,
                          child: Text(
                            meta.formattedValue,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: const Border(
                    bottom: BorderSide(color: AppColors.divider),
                    left: BorderSide(color: AppColors.divider, width: 0.5),
                    top: BorderSide(color: AppColors.divider, width: 0.5),
                  ),
                ),
                minY: 0,
                maxY: (maxY / 25).ceil() * 25 + 25,
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (spot) => Colors.transparent,
                    getTooltipItems: (List<LineBarSpot> lineBarsSpot) {
                      return lineBarsSpot.map((lineBarSpot) {
                        final time = dataX[lineBarSpot.x.toInt()];
                        return LineTooltipItem(
                          '$time\n${lineBarSpot.y.toStringAsFixed(2)}',
                          const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: dataY
                        .asMap()
                        .entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value))
                        .toList(),
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.28),
                          AppColors.primary.withValues(alpha: 0.05),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
