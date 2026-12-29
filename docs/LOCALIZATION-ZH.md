# 简体中文本地化（zh-CN）

本项目原本没有 i18n 层，界面文案直接写在视图、命令表与设置元数据中。本工作树在**表现层**加入简体中文本地化，因此命令标识、快捷键、变量占位符、协议字段和搜索关键词保持原样，原有功能不受影响。

## 启用方式

- 启动参数：`switchblade --lang zh-CN`（`--lang en` 回到英文；缺省仍为英文）。
- 环境变量：`SWITCHBLADE_LANG=zh-CN`（命令行 `--lang` 优先于环境变量）。
- 本地启动脚本：

  ```sh
  ./scripts/run-zh.sh              # 打开中文版启动器
  ./scripts/run-zh.sh --demo       # 演示数据
  ```

  脚本等价于 `scripts/run.sh --lang zh-CN`，不会改动系统已安装的 Switchblade。

## 实现位置

- `src/i18n/i18n.blood`：`UiLang` 语言枚举、`--lang`/环境变量解析、动态文案规则（计数、相对时间、`A · B` 组合、回退搜索项、Hyperkey 说明、天气与蓝牙数值等）。
- `src/i18n/zh_table*.blood`：约 3100 条精确词条表（`zh_exact` 分片查找），由人工校对词条与批量机器翻译后统一修正品牌名/术语生成。
- `src/views/view_primitives.blood`、`src/views/view_draw.blood`：`LauncherViewState.lang`、`view_text_w_lang` 与 `view_ink_text` 的翻译注入；文字宽度在绘制前按中文文案测量，避免胶囊、右对齐与截断错位。
- 各 `view_*.blood` / `settings` / `chat` / `dictionary` / `translator` / `timers` / `weather` / `contacts` 等：把宽度测量与 `view_fit_text` 切换为按语言计算；计时器 slab 文本、联系人字段标签与天气 “Clear（晴）” 做专门处理（避免与 “Clear（清除）” 按钮冲突）。
- `src/search/commands.blood`、`src/search/results_rank.blood`、`src/settings/settings_search.blood`：为命令和设置追加中文检索词，使 `剪贴板`、`深色`、`计时器` 等中文查询可直接找到对应命令/设置；英文查询结果与排序保持不变。
- `src/cli_args.blood`、`src/boot.blood`：`--lang` 参数与 `SWITCHBLADE_LANG` 解析。
- `scripts/run-zh.sh`：中文启动脚本。

## 覆盖范围

主搜索页、操作菜单、设置及全部设置子页/弹层、剪贴板、表情、快捷链接、片段、翻译、天气、计时器、词典、日程、进程、音频、蓝牙、通讯录、系统监视器、测速、存储、相机、GIF、聊天、欢迎引导、各类卡片与页脚提示、状态提示与动态拼接文案。

## 已知限制

- 用户内容、应用名、文件名、剪贴板正文、联系人/日程/浏览器标签标题、词典释义与演示数据保持原文（仅界面框架、按钮和提示中文化）。
- 中文搜索词仅覆盖内置命令与设置项标题；第三方脚本/快捷链接本身的中文名称仍需用户自行添加别名。
- 原生 macOS 通知按钮（如会议通知的 Join）与 Info.plist 权限用途说明仍为英文。
- `ctl inspect` 的结构化无障碍标签仍返回英文模型字段（视觉界面已中文化）。
- 初始示例片段/快捷链接正文及部分机器翻译摘要未逐条人工润色，个别长句可能略显书面化。
