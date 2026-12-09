import 'package:flutter/material.dart';

/// `VoidFutureBuilder` 是一个适配于 GetX 包的 `FutureBuilder` 封装组件
///
/// 通过传入 `future` 和 `builder` 参数，达成对 `Future<void>` 类型的数据的构建
/// 由 `VoidFutureBuilder` 负责局部组件初始化
/// 由 `builder` 绑定 `Obx` 来负责局部组件的后续更新
class VoidFutureBuilder extends StatefulWidget {
  final Future<void>? future;
  final Widget Function(BuildContext context) builder;

  const VoidFutureBuilder(
      {super.key, required this.future, required this.builder});

  @override
  State<VoidFutureBuilder> createState() => _VoidFutureBuilderState();
}

class _VoidFutureBuilderState extends State<VoidFutureBuilder> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: widget.future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return widget.builder(context);
          }
          // 列表子节点高度不限，居中组件会把视口撑爆。有界区域（底栏上方的剩余空间、
          // 固定高度卡片）仍把菊花放在正中。
          return LayoutBuilder(
            builder: (context, constraints) {
              const spinner = CircularProgressIndicator();
              if (constraints.hasBoundedHeight) {
                return const Center(child: spinner);
              }
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  heightFactor: 1,
                  widthFactor: 1,
                  child: CircularProgressIndicator(),
                ),
              );
            },
          );
        });
  }
}
