# form_cart（课堂作业八）

移动应用软件开发 · 第10周“交互与状态管理”课堂案例复现与自主实践。工程位于既有 `fitness` 仓库的 `labs/form_cart/` 目录，与根目录健身应用独立运行。

## 已实现

- 登录表单：学号必填、长度（10～11 位，兼容本校 11 位学号）、纯数字格式；密码必填、不少于 6 位；不合法时禁用登录并在输入框下方显示错误。
- 状态提升：购物车结算勾选集合放在 `CartPage`，商品卡只拿参数、通过回调上报，底部结算栏读取同一份父级状态。
- Provider 跨页共享：`CartModel extends ChangeNotifier`；`context.watch` 驱动登录页/购物车页 AppBar 角标与汇总条，事件中用 `context.read` 调用 `add/decrease/removeAll/toggleFavorite`。
- 手势：双击商品信息区收藏，长按删除；手势只包商品信息区，不与加减按钮抢手势。
- 4 件虚构商品、数量加减、全选、合计与模拟结算。

## 运行与验收

```powershell
flutter pub get
flutter run -d windows
```

验收演示入口（桌面端直接运行 exe 时使用环境变量，避免 Flutter 引擎接管 `--demo`）：

```powershell
$env:APP_DEMO='login_error'   # 预填非法学号/密码并触发校验
$env:APP_DEMO='cart'          # 预置 2 件商品、收藏与角标
flutter run -d windows
```

也可以直接双击 `build\windows\x64\runner\Release\form_cart.exe`。

## 测试

```powershell
dart analyze lib test
flutter test
```

覆盖：CartModel 数量/总价/收藏、三条校验、合法账号命名路由跳转、跨页角标、双击收藏与长按删除。

## AI 使用说明

本工程在 DeepSeek Harness AI 助手辅助下完成脚手架、方案与测试编写；所有功能通过本地测试与 Windows 桌面实机截图验证。代码中未使用真实用户数据，商品与账号均为教学演示数据。
