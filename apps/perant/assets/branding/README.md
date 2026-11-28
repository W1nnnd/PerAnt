# PerAnt 启动图标

图标沿用 Concept 06 的“小蚁”形象，保留鼠尾草绿毛毡、奶油白脸部、棕色眼睛、微笑与两根触角。透明头像由 `image_gen` 参考既有的 `welcome.png` 生成。 [小蚁原图](../companion/welcome.png)

- `perant-launcher-head-source-v2.png` 是用于导出的透明源图。
- `perant-launcher-icon-1024.png` 是奶油白底、不透明的 RGB 主图，供平台导出与 README 使用。
- `ICON_EXPORTS.json` 记录源图及平台导出的尺寸、字节数、SHA-256 与安全区检查。

`export_icons.py` 只进行标准资源导出：透明留白裁切、等比缩放/补边、填充统一背景色、单色 alpha 导出与平台尺寸转换，不重画角色、不改表情或颜色。Android 自适应前景使用 108dp 画布，alpha 大于 8 的可见主体完全位于中央直径 66dp 的安全圆内；背景为 `#F8F8F3`。Android 常规图标覆盖 mdpi 至 xxxhdpi；iOS 按现有 AppIcon Contents 清单导出全部 15 个文件，均不含 alpha。

在项目根目录、已安装 Pillow 的 Python 环境中可重复导出：

```sh
python3 apps/perant/assets/branding/export_icons.py
```

Flutter 角色素材来自 `assets/companion`。Android 和 iOS 图标分别从各自的平台资源目录打包。
