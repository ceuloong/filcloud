import 'dart:async';
import 'dart:ui';

import 'package:fils_link/package/save_data.dart';
import 'package:fils_link/page/security_center_page.dart';
import 'package:fils_link/tool/app_session.dart';
import 'package:fils_link/page/asset_page.dart';
import 'package:fils_link/page/home_page.dart';
import 'package:fils_link/page/node_page.dart';
import 'package:fils_link/theme/app_theme.dart';
import 'package:fils_link/tool/app_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../page/message_page.dart';

class Start extends StatefulWidget {
  const Start({super.key});

  @override
  State<Start> createState() => _StartState();
}

class _StartState extends State<Start> {
  final PageController _pageController = PageController(initialPage: 0);
  final RxInt _currentIndex = 0.obs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_consumePasskeyOnboardingIfNeeded());
    });
  }

  final List<Widget> _pages = const [
    HomePage(),
    NodePage(),
    MessagePage(),
    AssetPage(),
  ];

  final List _bar = [
    'bar_1.svg',
    'bar_2.svg',
    'bar_3.svg',
    'bar_4.svg',
  ];

  final List _title = [
    '首页',
    '节点',
    '消息',
    '资产',
  ];

  Future<void> _consumePasskeyOnboardingIfNeeded() async {
    if (!AppSession.pendingPasskeyOnboardingSuggestion) return;
    AppSession.pendingPasskeyOnboardingSuggestion = false;
    final username = await SaveData.getUserInfo();
    if (username == null || !mounted) return;
    if (!await SaveData.shouldPromptPasskeyOnboarding(username)) return;
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('添加通行密钥'),
        content: const Text('可在「设置 → 安全中心」里添加通行密钥，以后免输密码登录。'),
        actions: [
          TextButton(
            onPressed: () async {
              await SaveData.markPasskeyOnboardingPrompted(username);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('我知道了'),
          ),
          FilledButton(
            onPressed: () async {
              await SaveData.markPasskeyOnboardingPrompted(username);
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (!mounted) return;
              await Navigator.of(context, rootNavigator: true).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const SecurityCenterPage(),
                ),
              );
            },
            child: const Text('前往安全中心'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 同步一次，确保冷启动/热重载后状态一致
    AppTabs.activeIndex.value = _currentIndex.value;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: Obx(
        () => Stack(
          children: [
            PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: _pages,
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    width: double.infinity,
                    height: AppInsets.tabBarHeight(context),
                    padding: EdgeInsets.only(bottom: bottomInset),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      border: const Border(
                        top: BorderSide(color: AppColors.divider),
                      ),
                    ),
                    child: Row(
                      children: List.generate(_bar.length, (index) {
                        final selected = _currentIndex.value == index;
                        final color = selected
                            ? AppColors.primary
                            : AppColors.textSecondary;
                        return Expanded(
                          child: InkWell(
                            onTap: () {
                              _pageController.animateToPage(
                                index,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                              _currentIndex.value = index;
                              AppTabs.activeIndex.value = index;
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _tabIcon(index, color),
                                const SizedBox(height: 2),
                                Text(
                                  _title[index],
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 首页图标资源缺失，用系统图标代替，避免加载失败。其余三个沿用已有 svg。
  Widget _tabIcon(int index, Color color) {
    if (index == 0) {
      return Icon(
        _currentIndex.value == 0 ? Icons.home_rounded : Icons.home_outlined,
        size: 24,
        color: color,
      );
    }
    return SvgPicture.asset(
      'assets/icons/${_bar[index]}',
      width: 24,
      height: 24,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
