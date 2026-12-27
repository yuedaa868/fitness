# animate_debug（课堂作业九）

移动应用软件开发 · 第11周“动画、调试与质量”课堂案例复现与自主实践。工程位于既有 `fitness` 仓库的 `labs/animate_debug/` 目录。

## 已实现

- 收藏列表：6 条虚构收藏项，长按切换收藏；`AnimatedScale` 做心跳放大、`AnimatedContainer` 做卡片高亮与边框过渡，列表项不创建 `AnimationController`。
- 详情页：封面使用 `Hero`（tag 为 `favorite-id`，每个条目唯一），内容用 `FadeTransition` 渐显；详情页仅 1 个 `AnimationController`，在 `dispose` 中释放。
- 问题 1（列表重建）：列表动画全部改隐式动画，`itemBuilder` 内 0 个控制器；`AnimationController.dispose` 配对。
- 问题 2（异步失败白屏）：详情页加载失败显示“加载失败”错误条与“重试”；全局注册 `FlutterError.onError` 与 `PlatformDispatcher.instance.onError`，把未捕获异常汇集到 `GlobalErrorBus`，由 App 顶层红色错误条统一展示。
- 调试验收页 `DebugPage`：显示问题 1/2 的修复要点，提供同步/异步异常注入按钮。

## 运行与验收

```powershell
flutter pub get
flutter run -d windows
```

桌面端演示入口：

```powershell
$env:APP_DEMO='detail'        # 直接打开详情页
$env:APP_DEMO='detail_error'  # 详情页模拟断网加载失败
$env:APP_DEMO='debug_error'   # 打开调试页并注入一次全局同步异常
flutter run -d windows
```

也可以直接双击对应的 Release exe。在详情页右上角菜单选择“模拟断网加载失败（演示）”，可验证错误条与重试闭环。

## 测试

```powershell
dart analyze lib test
flutter test
```

覆盖：收藏切换、Hero tag 唯一、详情渐显、错误条与重试、控制器释放无异常。

## AI 使用说明

本工程在 DeepSeek Harness AI 助手辅助下完成脚手架、实现与测试；运行、截图与逐项验收均在本地 Windows 环境完成。内容为教学演示虚构数据。
