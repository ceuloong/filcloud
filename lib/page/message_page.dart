import 'dart:ui';

import 'package:fils_link/tool/message_state_controller.dart';
import 'package:fils_link/theme/app_theme.dart';
import 'package:fils_link/tool/void_future_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

/// 已有的 message_2/3/4.svg 继续用。message_1、message_5 资源不存在，改用系统图标。
Widget _messageTypeIcon(int typeMod10) {
  final t = typeMod10 == 6 ? 3 : typeMod10;
  switch (t) {
    case 2:
      return _svgIcon('assets/icons/message_2.svg');
    case 3:
      return _svgIcon('assets/icons/message_3.svg');
    case 4:
      return _svgIcon('assets/icons/message_4.svg');
    case 5:
      return const Icon(Icons.campaign_outlined, color: AppColors.primary, size: 20);
    case 1:
    default:
      return const Icon(
        Icons.notifications_none,
        color: AppColors.primary,
        size: 20,
      );
  }
}

Widget _svgIcon(String asset) {
  return SvgPicture.asset(
    asset,
    width: 20,
    height: 20,
    colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
  );
}

class MessagePage extends StatefulWidget {
  const MessagePage({super.key});

  @override
  State<MessagePage> createState() => _MessagePageState();
}

class _MessagePageState extends State<MessagePage> {
  final MessageStateController _messageStateController =
      Get.put(MessageStateController());

  final PageController _pageController = PageController(initialPage: 0);
  final RxInt _currentIndex = 0.obs;

  final _list = [
    '全部',
    '预警',
    '系统',
  ];

  double _headerHeight(BuildContext context) =>
      MediaQuery.paddingOf(context).top + 48;

  /// 预警类消息列表（当前接口与「全部」同源，均为预警记录）
  Widget _buildAlertMessageList(BuildContext context) {
    return Obx(() {
      final messages = _messageStateController.messageData;
      if (messages.isEmpty) {
        return const _EmptyMessages();
      }
      return ListView.builder(
        padding: EdgeInsets.only(
          left: AppMetrics.pageHorizontal,
          right: AppMetrics.pageHorizontal,
          top: _headerHeight(context) + 12,
          bottom: AppInsets.tabBarHeight(context) + 12,
        ),
        itemCount: messages.length,
        itemBuilder: (BuildContext context, int index) {
          final int type = messages[index]['type'] % 10;
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 10),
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
                      child: _messageTypeIcon(type),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            messages[index]['node'],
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
                            messages[index]['typeStr'],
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
                const SizedBox(height: 10),
                Text(
                  messages[index]['content'],
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  messages[index]['timeShow'],
                  style: AppStyles.caption,
                ),
              ],
            ),
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        VoidFutureBuilder(
          future: _messageStateController.fetchMessageData(),
          builder: (context) {
            return PageView(
              controller: _pageController,
              onPageChanged: (index) {
                _currentIndex.value = index;
              },
              children: [
                _buildAlertMessageList(context),
                _buildAlertMessageList(context),
                const _EmptyMessages(),
              ],
            );
          },
        ),
        Positioned(
          top: 0,
          right: 0,
          left: 0,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                width: double.infinity,
                height: top + 48,
                padding: EdgeInsets.only(top: top),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.pageBackground.withValues(alpha: 0.92),
                  border: const Border(
                    bottom: BorderSide(color: AppColors.divider),
                  ),
                ),
                child: Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _list.map((item) {
                      final selected = _currentIndex.value == _list.indexOf(item);
                      return InkWell(
                        onTap: () {
                          final index = _list.indexOf(item);
                          _currentIndex.value = index;
                          _pageController.animateToPage(
                            index,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.linearToEaseOut,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.only(bottom: 6, top: 8),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: selected
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Text(
                              item,
                              style: TextStyle(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyMessages extends StatelessWidget {
  const _EmptyMessages();

  @override
  Widget build(BuildContext context) {
    final header = MediaQuery.paddingOf(context).top + 48;
    return Padding(
      padding: EdgeInsets.only(
        top: header,
        bottom: AppInsets.tabBarHeight(context),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: AppColors.textSecondary),
            SizedBox(height: 8),
            Text(
              '暂无消息',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
