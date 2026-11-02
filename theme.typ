#import "@preview/touying:0.8.0": *
#import "custom-outline.typ": custom-outline

// ============================================================================
// 常量定义 / Constants
// ============================================================================

#let DEFAULT-ASPECT-RATIO = "16-9"
#let DEFAULT-GRID-GUTTER = 10pt
#let DEFAULT-LOGO-HEIGHT = 2.3cm

// ============================================================================
// 工具函数 / Utility Functions
// ============================================================================

/// 验证宽高比参数并返回页面参数 / Validate aspect ratio and return page args
///
/// 支持 Typst 内置的 `"16-9"` / `"4-3"`，以及任意 `"W-H"` 格式（如 `"16-10"`）。
/// 校验逻辑直接复用 Touying 的 `utils.page-args-from-aspect-ratio`。
#let aspect-ratio-page-args(ratio) = utils.page-args-from-aspect-ratio(ratio)

/// 兼容旧接口：仅做校验 / Backward-compatible validation only
#let validate-aspect-ratio(ratio) = {
  let _ = aspect-ratio-page-args(ratio)
}

/// 配置背景参数 / Configure background parameters
///
/// 生成用于 `config-page` 的背景填充或背景图片配置。
/// 优先使用 `background-color`，其次使用 `fallback-color`。如果提供了 `background-img`，则会覆盖背景色设置。
#let configure-background(background-color: none, background-img: none, fallback-color: none) = {
  let args = (:)

  // 如果没有指定背景色和背景图，使用回退色
  let final-color = if background-img == none and background-color == none {
    fallback-color
  } else {
    background-color
  }

  if final-color != none {
    args.fill = final-color
  }

  if background-img != none {
    args.background = {
      set image(fit: "stretch", width: 100%, height: 100%)
      background-img
    }
  }

  args
}

/// 图片便捷函数 / Image helper
///
/// 参数 / Parameters:
/// - `place`: 图片放置方式
/// - `path`: 图片路径 / Image path
/// - `width`: 图片宽度 / Image width (default: auto)
/// - `height`: 图片高度 / Image height (default: auto)
/// - `caption`: 图片标题 / Image caption (default: none)
/// - `numbering`: 编号格式 / Numbering format (default: none)
#let img(place: center + horizon, path, width: auto, height: auto, caption: none, numbering: none) = {
  align(place, figure(
    image(path, width: width, height: height),
    caption: caption,
    numbering: numbering,
  ))
}

// ============================================================================
// 提示框 / Callout Boxes
// ============================================================================

// 内置提示框类型：可选标签、语义色键、标签文字颜色
#let _callout-kinds = (
  note: (label: "注", color: "primary", chip-text: "light"),
  tip: (label: "提示", color: "success", chip-text: "light"),
  warning: (label: "注意", color: "warning", chip-text: "dark"),
  important: (label: "重要", color: "error", chip-text: "light"),
  example: (label: "示例", color: "tertiary", chip-text: "light"),
  conclusion: (label: "结论", color: "primary-dark", chip-text: "light"),
)

/// 提示框通用实现 / Generic callout implementation
///
/// 由 `touying-fn-wrapper-raw` 包一层，因此可以读取当前主题的配色，
/// 框内也支持 `#pause` / `#only` 等动画内容。
#let _callout(
  self: none,
  body,
  kind: "note",
  title: auto,
  label: none,
  color: auto,
) = {
  let spec = _callout-kinds.at(kind, default: none)
  assert(
    spec != none,
    message: "callout: 未知类型 \"" + str(kind) + "\"，可用类型: " + _callout-kinds.keys().join(", "),
  )
  let accent = if color == auto { self.colors.at(spec.color) } else { color }
  let chip-text-fill = if spec.chip-text == "dark" {
    self.colors.neutral-darkest
  } else {
    self.colors.neutral-lightest
  }
  let title-fill = if kind == "warning" { accent.darken(35%) } else { accent }
  // 默认不加标签；label: true / auto 显示内置标签，也可传自定义标签内容
  let show-label = label != none and label != false
  let label-body = if label == true or label == auto { spec.label } else { label }
  // 默认不显示标题行，只有显式传入 title 时才渲染
  let title-body = if title == none or title == auto { none } else { title }

  let chip = if show-label {
    box(
      fill: accent,
      radius: 3.5pt,
      inset: (x: 0.5em, y: 0.12em),
      text(size: 0.8em, weight: "bold", fill: chip-text-fill, label-body),
    )
  }

  let header = if show-label and title-body != none {
    grid(
      columns: (auto, 1fr),
      column-gutter: 0.6em,
      align: horizon,
      chip,
      text(size: 0.95em, weight: "bold", fill: title-fill, title-body),
    )
  } else if show-label {
    chip
  } else if title-body != none {
    text(size: 0.95em, weight: "bold", fill: title-fill, title-body)
  }

  block(
    width: 100%,
    above: 0.6em,
    below: 0.6em,
    radius: 10pt,
    inset: (top: 0.55em, bottom: 0.55em, left: 0.9em, right: 0.8em),
    fill: accent.transparentize(90%),
    stroke: (left: 3pt + accent),
    {
      set par(justify: false)
      if header != none {
        header
        v(0.35em, weak: true)
      }
      body
    },
  )
}

/// 提示框 / Callout box
///
/// 用法 / Usage:
/// ```typst
/// #callout(kind: "note")[内容]
/// #callout(kind: "tip", title: [自定义标题])[内容]
/// #callout(kind: "warning", label: true)[显示内置类型标签]
/// ```
///
/// 参数 / Parameters:
/// - `body`: 内容；支持 `#pause` 等动画
/// - `kind`: 类型，可选 `"note"`、`"tip"`、`"warning"`、`"important"`、`"example"`、`"conclusion"`
/// - `title`: 标题；默认 `auto`（不显示标题行），传内容则显示标题
/// - `label`: 标签；默认 `none`（不显示），`true`/`auto` 显示内置标签，也可传自定义标签内容
/// - `color`: 覆盖强调色（默认跟随主题语义色）
#let callout(body, kind: "note", title: auto, label: none, color: auto) = touying-fn-wrapper-raw(
  _callout.with(kind: kind, title: title, label: label, color: color),
  body,
)

/// 注解框 / Note box
#let note(body, title: auto, label: none, color: auto) = callout(body, kind: "note", title: title, label: label, color: color)

/// 提示框 / Tip box
#let tip(body, title: auto, label: none, color: auto) = callout(body, kind: "tip", title: title, label: label, color: color)

/// 注意框 / Warning box
#let warning(body, title: auto, label: none, color: auto) = callout(body, kind: "warning", title: title, label: label, color: color)

/// 重要框 / Important box
#let important(body, title: auto, label: none, color: auto) = callout(body, kind: "important", title: title, label: label, color: color)

/// 示例框 / Example box
#let example(body, title: auto, label: none, color: auto) = callout(body, kind: "example", title: title, label: label, color: color)

/// 结论框 / Conclusion box
#let conclusion(body, title: auto, label: none, color: auto) = callout(body, kind: "conclusion", title: title, label: label, color: color)
// ============================================================================
// 颜色配置系统 / Color Configuration System
// ============================================================================

// 基础颜色调色板 / Base Color Palette
//
// 该调色板只作为默认语义色的来源，也可在内容中直接引用（如 fletcher 连线颜色）。
#let default-color-palette = (
  // 主色调 / Primary Colors
  primary: rgb("#174994"),
  primary-light: rgb("#1f5db9"),
  primary-dark: rgb("#0d2d5c"),
  // 次要颜色 / Secondary Colors
  secondary: rgb("#1f5db9"),
  secondary-light: rgb("#1b67da"),
  secondary-dark: rgb("#164a8f"),
  // 第三颜色 / Tertiary Colors
  tertiary: rgb("#1b67da"),
  tertiary-light: rgb("#4d8be8"),
  tertiary-dark: rgb("#1252b3"),
  // 中性色 / Neutral Colors
  white: rgb("#ffffff"),
  black: rgb("#000000"),
  gray-light: rgb("#f5f5f5"),
  gray: rgb("#cccccc"),
  gray-dark: rgb("#666666"),
  // 文字颜色 / Text Colors
  text: black.transparentize(20%),
  text-light: black.transparentize(40%),
  text-inverse: white,
  // 功能性颜色 / Functional Colors
  success: rgb("#28a745"),
  warning: rgb("#ffc107"),
  error: rgb("#dc3545"),
  info: rgb("#17a2b8"),
)

// 语义化颜色映射 / Semantic Color Mapping
//
// 键名与 Touying 的 `config-colors` 对齐：Touying 识别的键（`primary`、`primary-light`、
// `neutral-lightest` 等）会生效，其余键（`accent`、`highlight` 等）会原样存入 `self.colors`，
// 可在主题内部或内容中通过 `self.colors.<key>` 读取。
#let default-colors = (
  // 主题颜色
  primary: default-color-palette.primary,
  primary-light: default-color-palette.primary-light,
  primary-dark: default-color-palette.primary-dark,
  secondary: default-color-palette.secondary,
  secondary-light: default-color-palette.secondary-light,
  secondary-dark: default-color-palette.secondary-dark,
  tertiary: default-color-palette.tertiary,
  tertiary-light: default-color-palette.tertiary-light,
  tertiary-dark: default-color-palette.tertiary-dark,
  // 背景与文字颜色
  neutral-lightest: default-color-palette.white,
  neutral-darkest: default-color-palette.text,
  text-inverse: default-color-palette.text-inverse,
  // 主题扩展色
  accent: default-color-palette.primary,
  highlight: default-color-palette.primary,
  background-alt: default-color-palette.gray-light,
  border: default-color-palette.gray,
  divider: default-color-palette.gray-light,
  success: default-color-palette.success,
  warning: default-color-palette.warning,
  error: default-color-palette.error,
  info: default-color-palette.info,
)

// ============================================================================
// 默认样式配置 / Default Style Configuration
// ============================================================================

// 字体配置
//
// 每项都是候选字体数组，按顺序回退，便于在 Linux/CI（缺少思源字体）上仍能编译。
#let default-fonts = (
  serif: ("Times New Roman", "Source Han Serif SC", "Noto Serif CJK SC", "SimSun"),
  sans: ("Source Han Sans", "Noto Sans CJK SC", "Microsoft YaHei"),
)

// 文字样式配置
#let default-text-styles = (
  default: (
    font: default-fonts.serif,
    weight: "bold",
    lang: "zh",
    region: "cn",
    size: 22pt,
    fill: default-colors.neutral-darkest,
  ),
  heading: (
    font: default-fonts.sans,
    fill: default-colors.primary,
    weight: "bold",
  ),
  caption: (
    size: 15pt,
    font: default-fonts.serif,
    fill: default-colors.neutral-darkest,
  ),
  outline: (
    fill: default-colors.text-inverse,
    size: 30pt,
    weight: "bold",
    font: default-fonts.sans,
  ),
)

// 布局配置 / Layout Configuration
#let default-layout-config = (
  heading-numbering: "1.1", // 标题编号格式
  outline-block-above: 1.2em, // 大纲块上方间距
  logo-height: DEFAULT-LOGO-HEIGHT, // Logo 高度
  grid-gutter: DEFAULT-GRID-GUTTER, // 网格间距（slide 的分栏与目录页都会使用）
  margin: (
    // 页面边距
    top: 2.2em,
    bottom: 1em,
    x: 0.5em,
  ),
  header-ascent: 0em, // 页眉上升
  footer-descent: 0em, // 页脚下降
)

// ============================================================================
// 幻灯片函数 / Slide Functions
// ============================================================================

/// 获取当前页面活跃的标题 / Get the active heading of the current page
///
/// 在页眉等上下文内容中调用，返回当前位置之前最近的标题元素。
#let get-current-heading(level: auto) = {
  let target = if level == auto { heading } else { heading.where(level: level) }
  let headings = query(target)
  let current-page = here().page()
  headings.filter(h => h.location() != none and h.location().page() <= current-page).at(-1, default: none)
}

/// 演示文稿的默认幻灯片函数 / Default slide function for the presentation
///
/// **智能页眉适配 / Smart Header Adaptation:**
/// 本函数会自动检测当前上下文的标题层级并调整页眉布局：
/// - **标准模式**（当存在二级标题时）：左侧显示当前小节标题（二级），右侧显示章节标题（一级）和 Logo。
/// - **单级模式**（仅有一级标题时）：左侧显示章节标题（一级），右侧仅显示 Logo。适用于参考文献、结语等不需要二级标题的页面。
///
/// 参数说明 / Parameters:
/// - `config`: 幻灯片配置。可使用 `config-xxx` 设置配置，多个配置可用 `utils.merge-dicts` 合并
/// - `repeat`: 子幻灯片数量。默认为 `auto`，touying 将自动计算子幻灯片数量
/// - `setting`: 幻灯片设置。可用于添加 set/show 规则
/// - `composer`: 幻灯片布局组合器
///   - 数组（如 `(1fr, 2fr)`）会转为 `grid.with(columns: ..., rows: composer-r)`
///   - 函数会原样传给 touying
///   - 相对长度（如 `100%`）会被 touying 当作单列 `components.side-by-side`：**多个 body 会上下堆叠**
/// - `composer-r`: 当 `composer` 为数组时的行配置
/// - `size`: 缩放正文文字（标题大小保持基准）
/// - `..bodies`: 幻灯片内容。语法: `#slide[A][B][C]`
#let slide(
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  composer-r: 100%,
  size: auto,
  ..bodies,
) = touying-slide-wrapper(self => {
  let header(self) = {
    set align(top)
    grid(
      rows: (auto, auto),
      row-gutter: 3mm,
      if self.store.progress-bar {
        components.progress-bar(height: 7pt, self.colors.primary, self.colors.tertiary)
      },
      block(
        inset: (left: 0.4em, right: 0.3em),
        components.left-and-right(
          text(
            ..self.store.text-styles.heading,
            fill: self.colors.primary,
            size: 1.4em,
            context {
              let last-heading = get-current-heading()
              if last-heading != none and last-heading.level > 1 {
                utils.call-or-display(self, self.store.header)
              } else {
                utils.call-or-display(self, utils.display-current-heading(level: 1))
              }
            },
          ),
          text(
            ..self.store.text-styles.heading,
            fill: self.colors.primary-light,
            size: 1.1em,
            context {
              let last-heading = get-current-heading()
              if last-heading != none and last-heading.level > 1 {
                utils.call-or-display(self, self.store.header-right)
              } else {
                utils.call-or-display(
                  self,
                  box(baseline: 15%, width: auto, height: 28pt)[
                    #self.info.at("logo-header", default: self.info.at("logo1", default: none))
                  ],
                )
              }
            },
          ),
        ),
      ),
    )
  }
  let footer(self) = {
    set align(center + bottom)
    set text(font: self.store.text-styles.heading.font, size: 0.6em, weight: "bold")
    {
      let cell(..args, it) = components.cell(
        ..args,
        inset: 0mm,
        align(horizon, text(fill: self.colors.primary-lightest, it)),
      )
      show: block.with(width: 100%, height: auto)
      grid(
        columns: self.store.footer-columns,
        rows: 2em,
        cell(fill: self.colors.primary, utils.call-or-display(self, self.store.footer-a)),
        cell(fill: self.colors.secondary, utils.call-or-display(self, self.store.footer-b)),
        cell(fill: self.colors.tertiary, utils.call-or-display(self, self.store.footer-c)),
      )
    }
  }
  let self = utils.merge-dicts(
    self,
    config-page(
      header: header,
      footer: footer,
    ),
  )
  let composer = if type(composer) == array {
    grid.with(
      columns: composer,
      rows: composer-r,
      gutter: self.store.layout-config.grid-gutter,
    )
  } else {
    composer
  }
  let bodies-pos = bodies.pos()
  if size != auto {
    bodies-pos = bodies-pos.map(body => {
      set text(size: size)
      // 恢复标题的大小基准，即标题不随正文缩放
      show heading: set text(size: self.store.text-styles.default.size)
      body
    })
  }
  touying-slide(
    self: self,
    config: config,
    repeat: repeat,
    setting: setting,
    composer: composer,
    ..bodies.named(),
    ..bodies-pos,
  )
})


/// 演示文稿的标题幻灯片 / Title slide for the presentation
///
/// 用于创建演示文稿的封面页。会自动获取 `config-info` 中的元数据。
/// 你也可以直接向此函数传递参数来覆盖全局配置。
///
/// 版式会按封面内容动态生成行高：多作者（`authors` 为数组）时每位作者占一行，
/// 没有 logo / institution / date 时自动省略对应行。
///
/// 示例 / Example:
/// ```typst
/// #show: university-theme.with(
///   config-info(
///     title: [标题],
///     logo: emoji.school,
///   ),
/// )
///
/// #title-slide(subtitle: [副标题])
/// ```
///
/// 参数 / Parameters:
/// - `extra`: 额外传递给 `touying-slide` 的命名参数字典，如 `(repeat: 2,)`
/// - `..args`: 用于覆盖 `info` 的参数，如 `title`, `subtitle`, `authors`, `institution`, `date`, `logo` 等
#let title-slide(
  extra: (:),
  ..args,
) = touying-slide-wrapper(self => {
  let info = self.info + args.named()

  // authors 兼容 author；统一为数组，逐个作者占一行
  let authors = if "authors" in info {
    info.authors
  } else if "author" in info {
    info.author
  } else {
    none
  }
  let author-contents = if authors == none {
    ()
  } else if type(authors) == array {
    authors
  } else {
    (authors,)
  }

  let heading-font = self.store.text-styles.heading.font
  set text(font: heading-font)

  let logo-cell = if info.at("logo", default: none) != none {
    box(height: 6cm)[
      #text(fill: self.colors.primary, info.logo)
    ]
  }
  let title-cell = box(width: auto)[
    // 主标题 - 居中对齐
    #align(center, text(weight: "extrabold", size: 2em, fill: self.colors.primary-lightest, info.title))
    #v(20pt, weak: true)
    // 副标题 - 相对于主标题区域右对齐
    #if info.at("subtitle", default: none) != none [
      #v(10pt, weak: true) // 调整间隔
      #align(right, text(size: 1.3em, fill: self.colors.primary-lightest, info.subtitle))
    ]
  ]
  let author-cells = author-contents.map(author => text(
    size: 1.2em,
    fill: self.colors.neutral-darkest,
    author,
  ))
  let institution-cell = if info.at("institution", default: none) != none {
    parbreak()
    text(font: heading-font, weight: "bold", size: 1.1em, info.institution)
  }
  let date-cell = if info.at("date", default: none) != none {
    parbreak()
    text(font: heading-font, weight: "bold", size: 1.1em, utils.display-info-date(self))
  }

  // 按实际内容动态生成行/单元格。首行始终保留 Logo 槽位，
  // 保证没有 logo 时版式比例与有 logo 时一致，而不会让标题色块铺满整页。
  let rows = (6.5fr,)
  let cells = (if logo-cell != none { logo-cell } else { [] },)
  let title-row-index = 1
  rows.push(4fr)
  cells.push(title-cell)
  for author-cell in author-cells {
    rows.push(2.5fr)
    cells.push(author-cell)
  }
  if institution-cell != none {
    rows.push(3fr)
    cells.push(institution-cell)
  }
  if date-cell != none {
    rows.push(auto)
    cells.push(date-cell)
  }
  // 只有标题时补一个空白尾行，避免标题色块一直延伸到页面底部
  if author-cells.len() == 0 and institution-cell == none and date-cell == none {
    rows.push(4fr)
    cells.push([])
  }

  let body = grid(
    ..cells,
    rows: rows,
    columns: 100%,
    align: center + horizon,
    fill: (x, y) => if y == title-row-index { self.colors.primary } else { self.colors.neutral-lightest },
  )

  self = utils.merge-dicts(
    self,
    config-common(freeze-slide-counter: true),
    config-page(fill: self.colors.neutral-lightest, margin: (top: 0em, bottom: 0.5em, x: 0em)),
  )
  touying-slide(self: self, ..extra, body)
})

/// 演示文稿的新章节幻灯片 / New section slide for the presentation
///
/// 通常不需要手动调用，Touying 会在遇到一级标题时自动调用此函数。
/// 显示当前章节的大纲视图。
///
/// 可通过 `config-common(new-section-slide-fn: ...)` 自定义或替换。
///
/// 示例 / Example:
/// ```typst
/// config-common(new-section-slide-fn: new-section-slide)
/// ```
///
/// 参数 / Parameters:
/// - `body`: 章节幻灯片的主体内容（由 touying 自动传入，通常为空）
#let new-section-slide(body) = touying-slide-wrapper(self => {
  let slide-body = {
    set align(horizon)
    show: pad.with(left: 15%, right: 15%)

    custom-outline(
      title: none,
      filter: hd => {
        if hd.relation != none and not hd.relation.unrelated {
          hd.level <= 2 // 当前章节及相关内容显示 1-2 级
        } else {
          hd.level == 1 // 其他章节只显示一级标题
        }
      },
      depth: 2,
      transform: (hd, it) => {
        set text(font: self.store.text-styles.default.font)
        set text(size: 1.4em, fill: self.colors.primary, weight: "black") if hd.relation != none and hd.relation.same
        set text(size: 1.2em, fill: self.colors.primary, weight: "bold") if hd.relation != none and hd.relation.child
        // 一级标题之间互为兄弟；兄弟页与无关页使用同一套弱化样式，保持章节页观感
        set text(size: 1.1em, fill: text.fill.transparentize(20%)) if hd.relation != none and (hd.relation.sibling or hd.relation.unrelated)
        it
      },
    )

    body
  }
  self = utils.merge-dicts(
    self,
    config-page(fill: self.colors.neutral-lightest),
  )
  touying-slide(self: self, slide-body)
})


/// 聚焦幻灯片 / Focus slide - 突出显示重点内容
///
/// 用于强调关键信息或重要结论，使用全屏背景和居中大号文字。
///
/// 示例 / Examples:
/// ```typst
/// // 基本用法
/// #focus-slide[重要内容!]
///
/// // 自定义背景色
/// #focus-slide(background-color: rgb("#c41e3a"))[
///   警告信息
/// ]
///
/// // 使用背景图片
/// #focus-slide(background-img: image("bg.jpg"))[
///   #set text(fill: white)
///   图片背景上的文字
/// ]
/// ```
///
/// 参数 / Parameters:
/// - `background-color`: 背景颜色（默认为主色调）
/// - `background-img`: 背景图片（默认为 none）
/// - `body`: 幻灯片内容
#let focus-slide(
  background-color: none,
  background-img: none,
  body,
) = touying-slide-wrapper(self => {
  // 使用工具函数配置背景
  let bg-args = configure-background(
    background-color: background-color,
    background-img: background-img,
    fallback-color: self.colors.primary,
  )

  self = utils.merge-dicts(
    self,
    config-common(freeze-slide-counter: true),
    config-page(margin: 1em, ..bg-args),
  )

  set text(fill: self.colors.primary-lightest, weight: "bold", size: 2em)
  touying-slide(self: self, align(center + horizon, body))
})

/// 空白幻灯片 / Empty slide - 无页眉页脚的自定义幻灯片
///
/// 适合用于自定义布局的页面，如全图页或特殊排版页。
///
/// 参数 / Parameters:
/// - `background-color`: 背景颜色
/// - `background-img`: 背景图片
/// - `body`: 幻灯片内容
#let empty-slide(background-color: none, background-img: none, body) = touying-slide-wrapper(self => {
  let bg-args = configure-background(
    background-color: background-color,
    background-img: background-img,
    fallback-color: self.colors.primary,
  )
  self = utils.merge-dicts(
    self,
    config-common(freeze-slide-counter: true),
    config-page(margin: 0.4em, ..bg-args),
  )
  touying-slide(self: self, body)
})

/// 目录幻灯片 / Outline slide - 显示演示文稿大纲
///
/// 创建一个带有 logo 和目录的幻灯片。
///
/// 示例 / Examples:
/// ```typst
/// // 原生目录
/// #outline-slide()
///
/// // 使用上下文感知目录
/// #outline-slide(outline-fn: depth => custom-outline(depth: depth, title: none))
/// ```
///
/// 参数 / Parameters:
/// - `title`: 目录标题（默认为 "目录"）
/// - `logo`: logo 图片路径（可选，默认为 none）
/// - `depth`: 大纲深度（默认为 1）
/// - `columns`: 网格列配置（默认为 (1fr, 1.5fr)）
/// - `text-styles`: 文字样式配置（默认使用 default-text-styles）
/// - `layout-config`: 布局配置（默认使用 default-layout-config）
/// - `outline-fn`: 目录渲染函数，接收 `depth`，默认使用 Typst 原生 `outline`
#let outline-slide(
  title: [目录],
  logo: none,
  depth: 1,
  columns: (1fr, 1.5fr),
  text-styles: default-text-styles,
  layout-config: default-layout-config,
  outline-fn: (d) => outline(depth: d, title: none),
) = {
  empty-slide()[
    #set text(..text-styles.outline)
    #show outline.entry.where(
      level: 1,
    ): set block(above: layout-config.outline-block-above)
    #set align(center + horizon)
    #if logo != none {
      place(
        top + left,
        image(logo, height: layout-config.logo-height),
      )
    }
    #grid(
      columns: columns,
      gutter: layout-config.grid-gutter,
    )[
      #align(center + horizon)[
        #text(size: 60pt)[#title]
      ]
    ][
      #outline-fn(depth)
    ]
  ]
}

/// 矩阵幻灯片 / Matrix slide - 以网格形式显示内容块
///
/// 创建一个将内容块以网格形式显示的幻灯片，使用棋盘图案着色。
///
/// 网格配置规则 / Grid configuration rules:
/// - `columns` 为整数时：创建对应数量的 `1fr` 宽度列
/// - `columns` 为 `none` 时：根据内容块数量创建等宽列
/// - `columns` 为数组时：直接使用该数组作为列宽
/// - `rows` 为整数时：创建对应数量的 `1fr` 高度行
/// - `rows` 为 `none` 时：根据内容块和列数自动计算行数
/// - `rows` 为数组时：直接使用该数组作为行高
///
/// 示例 / Examples:
/// - `#matrix-slide[...][...]` 水平堆叠
/// - `#matrix-slide(columns: 1)[...][...]` 垂直堆叠
///
/// 参数 / Parameters:
/// - `columns`: 列配置
/// - `rows`: 行配置
/// - `..bodies`: 内容块
#let matrix-slide(columns: none, rows: none, ..bodies) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(
    self,
    config-common(freeze-slide-counter: true),
    config-page(margin: 0em),
  )
  touying-slide(self: self, composer: components.checkerboard.with(columns: columns, rows: rows), ..bodies)
})


// ============================================================================
// 主题配置函数 / Theme Configuration Function
// ============================================================================

/// Touying 大学主题 / Touying University Theme
///
/// 适用于中文学术演示的现代化主题。
///
/// 使用示例 / Example:
/// ```typst
/// #show: university-theme.with(
///   aspect-ratio: "16-9",
///   colors: theme-elegant-green,
/// )
/// ```
///
/// 参数说明 / Parameters:
/// - `aspect-ratio`: 幻灯片宽高比（默认 "16-9"；也可用 "4-3" 或任意 "W-H"，如 "16-10"）
/// - `progress-bar`: 是否显示进度条（默认 true）
/// - `header`: 页眉左侧内容（默认显示二级标题）
/// - `header-right`: 页眉右侧内容（默认显示一级标题和 `logo-header`）
/// - `footer-columns`: 页脚列配置（默认 (25%, 1fr, 25%)）
/// - `footer-a`: 页脚左侧内容（默认显示 `author`，无 `author` 时回退到 `authors`）
/// - `footer-b`: 页脚中间内容（默认显示标题）
/// - `footer-c`: 页脚右侧内容（默认显示日期和页码）
/// - `colors`: 语义化颜色表（默认使用 `default-colors`）。
///   与 `default-colors` 做深合并，因此可以只传需要覆盖的键；键名会被原样注入
///   Touying 的 `self.colors`，如 `theme-elegant-green.primary`。
/// - `text-styles`: 文字样式表（默认使用 `default-text-styles`），会保存到 `self.store.text-styles`
/// - `layout-config`: 布局配置（默认使用 `default-layout-config`），会保存到 `self.store.layout-config`
///
/// 说明 / Notes:
/// - 字体通过 `default-fonts` 或 `text-styles` 修改（不再提供 `fonts` 参数）
/// - 页面背景色来自 `colors.neutral-lightest`
/// - `colors` 至少应包含 `primary`、`secondary`、`tertiary`、`neutral-lightest`、`neutral-darkest`；
///   只覆盖部分键时会与默认值合并
#let university-theme(
  aspect-ratio: DEFAULT-ASPECT-RATIO,
  progress-bar: true,
  header: self => utils.display-current-heading(level: 2),
  header-right: self => [
    #utils.display-current-heading(level: 1)
    #box(baseline: 15%, width: auto, height: 28pt)[
      #self.info.at("logo-header", default: self.info.at("logo1", default: none))
    ]

  ],
  footer-columns: (25%, 1fr, 25%),
  footer-a: self => {
    if "author" in self.info {
      self.info.author
    } else if "authors" in self.info {
      self.info.authors
    } else {
      none
    }
  },
  footer-b: self => if self.info.short-title == auto {
    self.info.title
  } else {
    self.info.short-title
  },
  footer-c: self => {
    h(1fr)
    utils.display-info-date(self)
    h(1fr)
    context utils.slide-counter.display() + " / " + utils.last-slide-number
    h(1fr)
  },
  colors: (:),
  text-styles: default-text-styles,
  layout-config: default-layout-config,
  ..args,
  body,
) = {
  // 校验宽高比并解析页面参数（支持 16-9 / 4-3 / 任意 W-H，如 16-10）
  let page-args = aspect-ratio-page-args(aspect-ratio)

  // 与默认配色深合并：允许只覆盖部分键
  let effective-colors = utils.merge-dicts((: ..default-colors), colors)

  // 应用默认文字样式
  set text(..text-styles.default)

  show: touying-slides.with(
    config-page(
      ..page-args,
      fill: effective-colors.neutral-lightest,
      header-ascent: layout-config.header-ascent,
      footer-descent: layout-config.footer-descent,
      margin: layout-config.margin,
    ),
    config-common(
      slide-fn: slide,
      new-section-slide-fn: new-section-slide,
    ),
    config-methods(
      init: (self: none, body) => {
        // 应用标题样式
        set text(fill: self.colors.neutral-darkest)
        show heading: set text(..text-styles.heading, fill: self.colors.primary)
        set heading(numbering: layout-config.heading-numbering)

        // 应用图表标题样式
        show figure.caption: set text(..text-styles.caption, fill: self.colors.neutral-darkest)

        body
      },
      alert: utils.alert-with-primary-color,
    ),
    config-colors(..effective-colors),
    // 保存变量供后续使用
    config-store(
      progress-bar: progress-bar,
      header: header,
      header-right: header-right,
      footer-columns: footer-columns,
      footer-a: footer-a,
      footer-b: footer-b,
      footer-c: footer-c,
      text-styles: text-styles,
      layout-config: layout-config,
    ),
    ..args,
  )

  body
}
