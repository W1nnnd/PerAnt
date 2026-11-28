# PerAnt 项目首页

这里是 PerAnt 的静态介绍页，通过 GitHub Pages 发布。[项目首页](https://w1nnnd.github.io/PerAnt/)

初版由 OpenDesign 0.27.1 辅助制作。当前版沿用小蚁图标和暖白、鼠尾草绿的配色，并按实际设备截图重新排版。对话和电脑截图来自 0.0.27，文件截图来自 0.0.28。页面使用相对资源路径，无外部字体及构建依赖。[设计说明](DESIGN_BRIEF.md) · [Android 原图记录](../docs/images/README.md) · [MIT 许可证](LICENSE)

## 本地查看

从仓库根目录执行下面的命令，再打开 `http://127.0.0.1:8765/`。

```sh
python3 -m http.server 8765 --directory website --bind 127.0.0.1
```

## 发布

`main` 上的 `website/` 已提交后，将其发布到专用 `gh-pages` 分支。GitHub Pages 从该分支的根目录部署，`.nojekyll` 保留静态文件的目录结构。

```sh
git subtree push --prefix website origin gh-pages
```

变更下载入口时核对公开 Release 的 APK、摘要和对应源码材料。更新当前源码版本或截图时同步页面上的对应标注。
