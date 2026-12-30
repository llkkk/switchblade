# 简体中文本地化（zh-CN）

本项目原本没有 i18n 层，界面文案直接写在视图、命令表与设置元数据中。本工作树在**表现层**加入简体中文本地化，并明确区分「界面文案」与「用户/外部内容」：快捷键、命令标识、变量占位符、协议字段和搜索关键词保持原样，应用名、快捷链接名、设备名、用户输入等外部内容原样绘制，不被词条表误翻。

## 启用方式与默认语言

- **直接启动 `Switchblade.app` 默认是英文**（与上游一致）。只有用启动脚本、`--lang zh-CN` 或 `SWITCHBLADE_LANG=zh-CN` 时才启用中文。
- 解压后双击同目录的 `启动-Switchblade-中文版.command`：脚本按自身所在目录相对定位 `Switchblade.app` 并以 `--lang zh-CN` 启动；无需解压到固定路径，也不写死绝对路径。若尚未解压，脚本会提示先把 `Switchblade-zh-CN.app.zip` 解压到脚本所在目录。
- 手动启动：`open -n -a "<解压后的 Switchblade.app>" --args --lang zh-CN`。
- 环境变量：`SWITCHBLADE_LANG=zh-CN`（`--lang` 优先于环境变量；`--lang en` 回到英文）。
- 工作树内开发启动：

  ```sh
  ./scripts/build.sh --unsigned
  ./scripts/adhoc-sign-local.sh          # 本地 ad hoc 签名并校验 bundle 完整性
  ./scripts/run-zh.sh [--demo]           # 等价于 scripts/run.sh --lang zh-CN
  ```

  脚本不会改动系统已安装的 Switchblade，也不使用个人证书或系统安全设置。

## 本地包签名

`scripts/build.sh --unsigned` 产出的可执行文件带 linker ad-hoc 签名，但未封装资源，`codesign --verify --deep --strict` 会报 “code has no resources but signature indicates they must be present”。发布/分发前运行：

```sh
./scripts/adhoc-sign-local.sh
```

它对 `.build/Switchblade.app` 做本地 ad hoc 签名（`codesign --force --deep --sign - --identifier com.anomaly.switchblade.dev --timestamp=none`），生成 `Contents/_CodeSignature/CodeResources`，并通过 `codesign --verify --deep --strict --verbose=2`。每次重新构建后需重新运行该脚本；分发的 ZIP 来自已签名并校验的包。

## 实现位置

- `src/i18n/i18n.blood`：`UiLang` 语言枚举、`--lang`/环境变量解析、动态文案规则（计数、相对时间、`A · B` 组合、回退搜索项、Hyperkey 说明、天气/蓝牙/存储数值、日期等）。其中程序生成的 `Search <服务> for "<查询>"` 只翻译句式框架并原样保留服务名与查询，`<设备> + <N> connected` 只翻译连接数量并原样保留设备名。
- `src/i18n/zh_table*.blood`：约 3170 条精确词条表（`zh_exact` 分片查找），人工校对词条与机器翻译后统一修正品牌名/术语生成；统一使用「快捷链接」「强调色」「玻璃质感」「程序坞图标」「筛选设置」等术语。
- `src/views/view_primitives.blood`、`src/views/view_draw.blood`：`LauncherViewState.lang`、绘制原文的 `view_raw_text` / `view_raw_ink_text` / `view_raw_ink_text_hl`，以及按语言测量的 `view_text_w_lang` / `view_fit_text_lang`。所有输入框（搜索框、别名、片段、模板、快捷链接表单、设置子页输入、模型/动作过滤）及外部内容都走原文绘制与原始宽度测量，光标与选区按原文宽度对齐。
- 各 `view_*.blood` 与功能视图：根搜索行按 `DisplayRowKind` 区分（仅 Command / Pane / Transform 等界面行翻译标题与副标题；App、文件、快捷链接、片段、剪贴板、浏览器标签、窗口、菜单项、进程、联系人、词典条目、时钟/计算答案等原文保留）；快捷链接、片段、剪贴板、粘贴台、蓝牙/音频设备、聊天记录与模型名、存储路径、日程、卡片弹层等外部内容均走 raw 路径。
- `src/search/commands.blood`、`src/search/results_rank.blood`、`src/settings/settings_search.blood`：为内置命令和设置项追加仅中文查询可命中的检索词（英文关键词索引与排序不变）。
- `src/cli_args.blood`、`src/boot.blood`：`--lang` 参数与 `SWITCHBLADE_LANG` 解析。
- `scripts/run-zh.sh`、`scripts/adhoc-sign-local.sh`：中文启动与本地 ad hoc 签名校验脚本。
- `src/i18n/i18n_tests.blood`、`src/i18n/i18n_render_tests.blood`：语言解析、术语一致性、动态规则安全切片，以及搜索输入原样/光标对齐、外部标题/别名/设备名 raw、界面文案翻译的回归测试。

## 覆盖范围

主搜索页、操作菜单、设置及全部设置子页/弹层、剪贴板、表情、快捷链接、片段、翻译、天气、计时器、词典、日程、进程、音频、蓝牙、通讯录、系统监视器、测速、存储、相机、GIF、聊天、欢迎引导、各类卡片与页脚提示、状态提示与动态拼接文案；中文命令与设置搜索可用（如 `剪贴板`、`深色`、`计时器`、`蓝牙`）。

## 已知限制

- 用户/外部内容（应用名、文件名、快捷链接名、设备名、联系人/日程/浏览器标签标题、词典释义、聊天正文等）按设计保留原文。
- 中文搜索词覆盖内置命令与设置项标题（在 Root 搜索输入 `剪贴板`、`深色`、`计时器`、`蓝牙`、`强调色` 等可命中对应命令与设置项）；Settings 页内的筛选框仍按英文标题/关键词匹配，输入中文可能显示 0 个匹配；第三方脚本/快捷链接自身名称仍按原文检索（可自行添加别名）。
- 原生 macOS 会议通知按钮（Join）与 Info.plist 权限用途说明仍为英文；`ctl inspect` 的无障碍模型标签仍为英文。
- 初始示例片段/快捷链接的正文与部分机器翻译长句未逐条人工润色。
- 本机仅有 Command Line Tools、缺少 `xcrun metal`，因此全量测试中与 Metal 工具链相关的 2 项测试失败（与汉化无关，详见 `evidence/tests-full.txt`）；其余测试全部通过。
