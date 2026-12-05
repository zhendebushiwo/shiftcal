# 倒班表（ShiftCal）

化工/电力/医护倒班用的小 App：**自定义周期 → 自动排班 → 日历一眼看清 → 单天临时调班**。
Flutter 单代码库，同时产出 iOS（ipa）和 Android（apk）。

## 功能

- **今日**：大色块显示今天什么班、几点到几点、周期走到第几天；下一个班还有几天；最近 7 天一览
- **日历**：月视图，每天用班次色块标出；点任意一天可单独改成别的班或休息，不影响整体周期（黑框表示手动改过）
- **周期**：内置四班三倒、三班两倒、四班两倒、白夜休休、上24休48 五套模板；也能自己拼——每段选班次、天数随加随减，最长 30 天/段，段数不限；设定周期起始日后自动循环
- **班次**：白班 08:00-16:00、中班 16:00-00:00（跨天自动标"次日"）、夜班 00:00-08:00、休息
- 数据存本机（SharedPreferences），无账号、无网络、无广告

## 结构

```
app/lib/main.dart            入口 + 底部三个页签
app/lib/models.dart          班次 / 周期段 / 排班表结构、模板、日期推算
app/lib/store.dart           本地存取
app/lib/pages/home_page.dart 今日
app/lib/pages/calendar_page.dart 日历
app/lib/pages/settings_page.dart 周期设置
.github/workflows/build-mobile.yml  一键出 apk + ipa
```

## 打包

推到 GitHub 后进 Actions 跑 `build-mobile`：

- `android` job（ubuntu）：`flutter build apk --release` → 产物 `倒班表.apk`
- `ios` job（macos-15）：`flutter build ios --release --no-codesign` → 打包成 `倒班表-unsigned.ipa`

> 说明：CI 用 `flutter create` 现生成 android/ios 原生壳，再把 `app/lib` 和 `pubspec.yaml` 覆盖进去，所以仓库里不需要存 Xcode / Gradle 工程文件。

## 自签安装

- **iOS**：Sideloadly / AltStore 拖入 ipa，用自己的证书签；首次装完去「设置 → 隐私与安全性 → 开发者模式」打开
- **Android**：APK 是 debug 签名（CI 默认），手机允许「安装未知来源应用」即可装；要上架或长期分发得自己生成 keystore 签 release

## 想改的地方

- 班次时间/颜色：`app/lib/models.dart` 的 `defaultShifts()`
- 加预设模板：同文件的 `presets`
- 想要打卡/加班统计/导出图片：可以在 `home_page` 或新增页面扩展
