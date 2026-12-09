import 'package:fils_link/package/data.dart';
import 'package:fils_link/package/http_data.dart';
import 'package:fils_link/theme/app_theme.dart';
import 'package:fils_link/tool/app_session.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'login_page.dart';
import 'security_center_page.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('设置'),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('完成'),
          ),
        ],
      ),
      backgroundColor: AppColors.pageBackground,
      body: ListView(
        padding: EdgeInsets.only(
          top: 12,
          left: 16,
          right: 16,
          bottom: MediaQuery.paddingOf(context).bottom + 20,
        ),
        children: [
          _Group(
            children: [
              ListTile(
                title: const Text(
                  '安全中心',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondary,
                ),
                onTap: () {
                  Navigator.of(context, rootNavigator: true).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const SecurityCenterPage(),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          _Group(
            children: [
              ListTile(
                title: const Text(
                  '登出',
                  style: TextStyle(
                    color: AppColors.negative,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () {
                  HttpData.logout(Data.logoutUrl).then((value) {
                    if (value) {
                      AppSession.logoutAndReset();
                      Get.offAll(() => const LoginPage());
                    } else {
                      Get.snackbar('提示', '退出登录失败');
                    }
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppMetrics.radius),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
