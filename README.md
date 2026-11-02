# Touying University Theme for UCAS

基于 [Touying](https://github.com/touying-typ/touying) 的中文学术演示主题，面向中文学术汇报场景。本文档与当前仓库源码逐项对齐：

- `theme.typ`
- `color-themes.typ`
- `custom-outline.typ`

## 预览

![封面](image/README/main_1.png)

![目录](image/README/main_2.png)

![章节页](image/README/main_3.png)

![内容页](image/README/main_4.png)

## 项目定位

这个模板的目标是：

- 给出开箱即用的中文学术演示视觉规范（页眉、页脚、章节页、目录页）
- 保持强可定制性（颜色、字体、布局、页眉页脚策略）
- 提供"上下文感知"目录能力（当前章节高亮、父子级联）
- 渲染结果可复现：编译零 warning，CI 自动检查

代码大量参考自以下项目：

- [tt-lectures](https://github.com/zeroeightysix/tt-lectures)
- [touying-buaa](https://github.com/Coekjan/touying-buaa)
- [typst-talk](https://github.com/OrangeX4/typst-talk)

## 仓库结构

```text
.
├── main.typ                 # 示例演示文稿（业务内容示例）
├── theme.typ                # 主题核心（布局、样式、幻灯片函数、主题入口）
├── color-themes.typ         # 预设配色与自定义主题生成器
├── custom-outline.typ       # 上下文感知目录模块
├── examples/callouts.typ    # 提示框组件示例
├── cite.bib                 # 示例参考文献
├── geoarchaeology.csl       # 示例参考文献样式
├── typst.toml               # 包元数据（Typst 0.15.1）
├── LICENSE                  # MIT
├── .github/workflows/build.yml
└── assets/                  # Logo、图片等素材（ASCII 文件名）
```

## 快速开始

### 软件环境

- 建议使用 [VSCode](https://code.visualstudio.com/) + [Tinymist](https://github.com/Myriad-Dreamin/tinymist)，仓库已附带 `.vscode/settings.json`
- Typst **0.15.1**（与 `typst.toml` 中的 `compiler` 字段一致）
- Touying **0.8.0**（与源码中的 `#import` 一致；0.8 需要 Typst 0.15+）
- 务必安装字体
  - Times New Roman
  - [Source Han Serif SC](https://source.typekit.com/source-han-serif/cn/)
  - [Source Han Sans](https://github.com/adobe-fonts/source-han-sans)
- 字体回退链定义在 `theme.typ` 的 `default-fonts` 中；Linux/CI 上会回退到 Noto CJK 字体

### 最小可运行示例

```typst
#import "@preview/touying:0.8.0": *
#import "theme.typ": *
#import "color-themes.typ": theme-ucas

#show: university-theme.with(
  colors: theme-ucas,
  config-info(
    title: [演示标题],
    author: [作者姓名],
    institution: [机构名称],
    date: datetime.today(),
    logo: image("assets/vi/UCAS/ucas-emblem.png"),
    logo-header: image("assets/vi/UCAS/ucas-emblem.png"),
  ),
)

#title-slide()

= 第一章

#slide[
  这是第一张内容页。
]
```

### 编译

```bash
typst compile main.typ
```

首次使用 Typst 包（`@preview/...`）时需要联网拉取依赖；之后会使用本地缓存。

### 导出模式（Touying 0.8）

同一份源码可以导出为放映版、阅读版（handout）或 A4 文章式讲稿：

```bash
# 放映版（默认）
typst compile --root . main.typ

# 阅读版：动画折叠到最后状态，适合课前发给听众
typst compile --root . --input export-mode=handout main.typ

# 文章式：A4 流式排版，适合讲稿/讲义
typst compile --root . --input export-mode=article main.typ
```

说明：`article` 模式需要配置 `config-article(...)`（映射标题/作者等字段，或用 `article-text` 写讲稿正文），否则标题块会使用 article 主题的占位内容；`handout` 模式的页脚总页数不变，动画子页会折叠。

## 主题入口：`university-theme`

`theme.typ` 的核心入口为：

```typst
#show: university-theme.with(...)
```

### 参数总览（按当前实现）

| 参数 | 默认值 | 实际作用 |
| ------------------ | -------------------------- | ------------------------------------------------------------------------ |
| `aspect-ratio` | `DEFAULT-ASPECT-RATIO`（"16-9"） | 支持 `"16-9"`、`"4-3"` 及任意 `"W-H"`（如 `"16-10"`），不合法会 `assert` |
| `progress-bar` | `true` | 控制内容页页眉进度条显示 |
| `header` | 当前二级标题 | 页眉左侧内容函数 |
| `header-right` | 一级标题 +`logo-header` | 页眉右侧内容函数 |
| `footer-columns` | `(25%, 1fr, 25%)` | 页脚三列宽度 |
| `footer-a` | `author`，缺省回退 `authors` | 页脚左侧 |
| `footer-b` | `short-title` 或 `title` | 页脚中间 |
| `footer-c` | 日期 + 页码 | 页脚右侧 |
| `colors` | `default-colors` | 语义色表，与默认配色**深合并**后注入 Touying；页面背景取自 `neutral-lightest` |
| `text-styles` | `default-text-styles` | 文本样式集合，保存进 `self.store.text-styles`，页眉/页脚/标题页共享 |
| `layout-config` | `default-layout-config` | 边距、标题编号、目录间距、分栏 gutter、Logo 高度等，保存进 `self.store` |

说明：

- 旧版本的 `fonts`、`color-palette` 参数已删除（此前未接入计算链路）。字体请改 `default-fonts` 或 `text-styles`。
- `colors` 只需覆盖想改的键；未提供的键使用 `default-colors` 中的值。
- Touying 识别的键（`primary`、`primary-light`、`secondary`、`tertiary`、`neutral-lightest`、`neutral-darkest` 等）会直接生效；`accent`、`highlight`、`background-alt`、`border`、`divider`、`success` 等扩展键会存入 `self.colors`，可在自定义幻灯片函数中读取。

### 渲染流程

`university-theme` 内部做了 5 件关键事情：

1. 校验宽高比并解析页面参数，合并配色（`default-colors` + 用户覆盖）。
2. 配置页面：纸张比例、背景色、页边距、页眉页脚位置。
3. 注册函数：`slide-fn: slide`、`new-section-slide-fn: new-section-slide`。
4. 初始化样式：正文/标题/图注颜色与编号。
5. 保存状态：把页眉页脚函数、`text-styles`、`layout-config` 写入 `config-store`，供 `slide()` 读取。

## `config-info` 字段说明

`config-info(...)` 是 Touying 提供的信息存储入口，本主题会读取以下字段：

| 字段            | 使用位置                                | 说明                                                     |
| --------------- | --------------------------------------- | -------------------------------------------------------- |
| `title`       | 标题页、页脚中列回退值                  | 主标题                                                   |
| `subtitle`    | 标题页                                  | 副标题                                                   |
| `author`      | 页脚左列（`footer-a` 默认值）           | 短作者名，建议设置                                       |
| `authors`     | 标题页（`author` 的优先级更低）         | 内容或数组；数组时每位作者占标题页一行                   |
| `institution` | 标题页                                  | 机构信息                                                 |
| `date`        | 标题页、页脚右列                        | 支持文本或日期                                           |
| `logo`        | 标题页                                  | 封面 Logo                                                 |
| `logo-header` | 页眉右侧                                | 页眉 Logo（兼容旧字段名 `logo1`）                       |
| `short-title` | 页脚中列                                | 不设时回退 `title`                                      |

## 幻灯片函数参考（`theme.typ`）

### `slide(...)`：标准内容页

常用参数：

- `config`: Touying 页面配置字典
- `repeat`: 子页数量（`#only/#uncover` 回调写法时建议显式给出）
- `setting`: 局部 `set/show` 注入
- `composer`: 布局器
  - 数组（如 `(1fr, 1.5fr)`）：转为 `grid`，行配置由 `composer-r` 控制
  - 函数：原样交给 Touying
  - 相对长度（如 `100%`）：单列布局，**多个 body 会上下堆叠**（不是"整页宽并排"）
- `size`: 缩放正文文字（标题大小保持基准）；内容偏多的页面可局部缩小，如 `size: 20pt`
- `..bodies`: 幻灯片内容。语法: `#slide[A][B][C]`

特性：

- 智能页眉：
  - 当前页存在二级标题时：左侧显示二级标题，右侧显示一级标题 + `logo-header`
  - 仅一级标题时：左侧回退到一级标题，右侧仅显示 `logo-header`
- 页眉/页脚会读取 `self.store.text-styles`、`self.store.layout-config`，因此二者传入后全局生效
- 页脚文字使用 `primary-lightest`（默认白），页脚三列为 `primary/secondary/tertiary`

### `title-slide(...)`：标题页

- 自动读取 `config-info`
- 冻结页码计数（`freeze-slide-counter: true`）
- 版式按内容动态生成行高：作者数组时逐人一行；没有 `logo`/`institution`/`date` 时自动省略对应行
- `extra` 可透传 `touying-slide` 的命名参数，例如 `#title-slide(extra: (repeat: 2,))`

### `new-section-slide(...)`：章节页

- 默认由 Touying 在一级标题处自动调用
- 内部使用 `custom-outline(...)`
- 默认策略：
  - 当前章节显示到二级（同级章节视为 sibling，统一弱化显示）
  - 其他章节仅显示一级

### `focus-slide(...)`：聚焦页

- 全屏强调页面，内容水平+垂直居中
- 冻结页码计数
- 可用 `background-color` 或 `background-img`
- 两者都不传时回退主色背景

### `empty-slide(...)`：空白页

- 无页眉页脚的自由页面
- 冻结页码计数
- 同样支持背景色/背景图

### `outline-slide(...)`：目录页

- 由 `empty-slide` 包装实现
- 左侧标题 + 右侧目录
- 可配置 `title/logo/depth/columns/text-styles/layout-config`
- 新增 `outline-fn` 参数，可注入上下文感知目录：

```typst
#outline-slide(
  logo: "assets/vi/UCAS/ucas-logo-horizontal-1-white.png",
  outline-fn: depth => custom-outline(depth: depth, title: none),
)
```

### `matrix-slide(...)`：矩阵页

- 使用 `components.checkerboard` 生成棋盘布局
- 冻结页码计数
- `columns/rows` 支持整数、数组或 `none`

### `img(...)`：图片便捷函数

签名：

```typst
#img(place: center + horizon, path, width: auto, height: auto, caption: none, numbering: none)
```

### 提示框 / Callout

主题内置六种提示框，默认**不显示标签、不显示标题**，只有内容；颜色跟随当前配色主题（`note`/`conclusion` 使用主题色）。完整示例见 [examples/callouts.typ](examples/callouts.typ)。

| 函数 | 语义色 | 典型用途 |
|---|---|---|
| `#note[...]` | `primary` | 补充说明、定义 |
| `#tip[...]` | `success` | 操作建议、经验 |
| `#warning[...]` | `warning` | 风险、易错点 |
| `#important[...]` | `error` | 关键结论、重点 |
| `#example[...]` | `tertiary` | 举例说明 |
| `#conclusion[...]` | `primary-dark` | 收束论述、总结 |

常用写法：

```typst
// 默认：只有内容，没有标签和标题
#note[默认不加标签，也不显示标题。]

// 需要标题时显式传入（只显示标题文字，不显示标签）
#tip(title: [实用技巧])[带自定义标题的提示框。]

// 需要标签时显式开启
#warning(label: true)[显示内置标签“注意”。]
#important(label: [自定义标签])[标签也可以传自定义内容。]

// 覆盖强调色
#callout(kind: "note", title: [自定义颜色], color: rgb("#7a5af8"))[...]
```

说明：

- `title` 默认 `auto`，**不显示标题行**；传内容时显示标题文字。
- `label` 默认 `none`，**不显示标签**；`true`/`auto` 显示内置标签（注/提示/注意/重要/示例/结论），也可传自定义标签内容。
- `color:` 可覆盖强调色；框体填充和左侧边条会自动由强调色派生。
- 框内支持 `#pause` / `#uncover` 等动画，可以在一页内逐步展开。
- 通用入口：`#callout(kind: "note", title: ..., label: ..., color: ..., body)`。

## 颜色主题（`color-themes.typ`）

### 内置主题

- `theme-ucas`
- `theme-elegant-green`
- `theme-modern-purple`
- `theme-vibrant-orange`
- `theme-deep-slate`
- `theme-sky-blue`
- `theme-professional-red`

主题是普通字典，键名与 Touying 语义色对齐；`university-theme` 会与 `default-colors` 深合并，因此只覆盖部分键也可以。

使用方式：

```typst
#import "color-themes.typ": theme-elegant-green

#show: university-theme.with(
  colors: theme-elegant-green,
  config-info(...),
)
```

只改主色：

```typst
#show: university-theme.with(
  colors: (primary: rgb("#8b0000")),
  config-info(...),
)
```

### 自定义主题

```typst
#import "color-themes.typ": create-custom-theme

#let my-theme = create-custom-theme(
  primary: rgb("#8b0000"),
  secondary: rgb("#cd5c5c"),
)

#show: university-theme.with(colors: my-theme, config-info(...))
```

也可以直接用 `make-theme(...)` 显式指定全部颜色。

### 素材说明

`assets/vi` 下有三套图标（文件名均为 ASCII）：

- `IVPP`：中国科学院古脊椎动物与古人类研究所
- `PKU`：北京大学
- `UCAS`：中国科学院大学

## 上下文目录（`custom-outline.typ`）

模块导出：

- `current-heading(level: auto, outlined: true)`：按级别取当前位置前最近标题（`level` 生效）
- `headings-context(target: heading.where(outlined: true))`
- `custom-outline(filter, transform, target, ..args)`

`custom-outline` 的 `hd` 上下文字段包含：

- `here-path` / `here-level`
- `level` / `path`
- `relation`：`same` / `parent` / `child` / `sibling` / `unrelated`（一级标题之间互为 sibling）
- `loc` / `heading`

示例：只高亮当前章节与子章节。

```typst
#import "custom-outline.typ": custom-outline

#custom-outline(
  filter: hd => hd.relation != none and (hd.relation.same or hd.relation.child),
  transform: (hd, it) => {
    if hd.relation.same {
      text(weight: "bold", size: 1.2em, it)
    } else {
      it
    }
  },
  depth: 2,
)
```

## 与 `main.typ` 的对应关系

`main.typ` 是完整示例，演示了：

- 通过 `presentation-info` 集中管理演示信息（含多作者数组、封面/页眉 Logo）
- `#show: university-theme.with(config-info(..presentation-info))`
- 自定义 `highlight` 文本函数（随 `strong` 的 alert 着色，跟随主题 primary）
- 通过 `outline-slide(outline-fn: ...)` 复用目录页并注入 `custom-outline`
- 幻灯片内的次级小标题（`#subheading`，不进入标题编号/大纲）
- 在“思考”部分使用 `#warning` / `#conclusion` 提示框突出小结与结论
- `#show quote` 与 `#show math.equation` 的局部排版定制

## 已知行为与注意事项

1. `aspect-ratio` 默认为 `"16-9"`，也支持 `"4-3"` 或任意 `"W-H"`（如 `"16-10"`）。示例内容中的固定宽度图片、Fletcher 图表按 16:9 调校，切换比例时请自行检查是否溢出。
2. Typst 不会对"内容超出单页可用高度"报错，内容会压到页脚甚至被裁剪。请自行控制单页信息量；内容偏多时可用 `#slide(..., size: 20pt)` 缩小正文，或拆分页面。
3. 标题页、章节页、聚焦页、空白页、矩阵页默认冻结页码计数；页脚显示的是"幻灯片序号/总页数"，与 PDF 物理页码可能不同（目录页中的页码同样是幻灯片序号）。
4. `outline-slide` 默认使用 Typst 原生 `outline()`；上下文感知行为请通过 `outline-fn` 注入 `custom-outline`。
5. `alternatives`/`uncover`/`only` 会计入子页数量，因此会生成额外的 PDF 页。
6. `composer: 100%` 表示单列布局，两个 body 会上下堆叠；需要并排请使用数组列宽。
7. 行内 `quote` 的引号由 `main.typ` 中的 show 规则补齐；块引用保留 Typst 默认缩进。
8. 字体缺失时 Typst 会回退到系统可用字体；CI 中通过安装 Noto CJK 保证中文正常渲染。
9. Touying 0.8 的 `export-mode` 支持 `slides`/`handout`/`article`；`article` 模式需自行配置 `config-article(...)`，默认标题块是占位内容。`detect-overflow` 需要 `breakable: false`，本主题默认未开启。

## 常见定制配方

### 关闭进度条

```typst
#show: university-theme.with(
  progress-bar: false,
  config-info(...),
)
```

### 自定义页眉页脚

```typst
#show: university-theme.with(
  header: self => [自定义左侧],
  header-right: self => [自定义右侧],
  footer-columns: (1fr, 2fr, 1fr),
  footer-a: self => [左],
  footer-b: self => [中],
  footer-c: self => [右],
  config-info(...),
)
```

### 覆盖章节页函数

```typst
#show: university-theme.with(
  config-common(
    new-section-slide-fn: new-section-slide,
  ),
  config-info(...),
)
```

### 修改字体

```typst
#show: university-theme.with(
  text-styles: (
    ..default-text-styles,
    default: (..default-text-styles.default, font: ("Source Han Serif SC",)),
    heading: (..default-text-styles.heading, font: ("Source Han Sans",)),
  ),
  config-info(...),
)
```

---

## 开发与验证

- 编译：`typst compile --root . main.typ`（另有 `handout` / `article` 导出模式，见上文）
- 组件示例：`typst compile --root . examples/callouts.typ`
- 语法/格式：VSCode + Tinymist（typstyle）
- CI：GitHub Actions（`.github/workflows/build.yml`）使用 Typst 0.15.1 + Noto CJK 字体，编译 slides / handout / article 以及提示框示例
- 素材命名统一为 ASCII，避免跨平台/脚本路径问题
- 如计划二次开发，建议按顺序阅读：

1. `theme.typ`（主题入口与页面函数）
2. `custom-outline.typ`（上下文目录机制）
3. `color-themes.typ`（主题色组织方式）

## License

[MIT](LICENSE)。上游参考项目的版权归其作者所有。
