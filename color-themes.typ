// ============================================================================
// 颜色主题集合 / Color Themes Collection
// ============================================================================
// 预定义的颜色主题，可直接导入使用。
//
// 主题是普通字典，键名与 Touying 的 `config-colors` 语义对齐；
// `university-theme` 会把它与默认配色深合并，因此只覆盖部分键也可以。
// Version: 2.0.0
// ============================================================================

// ============================================================================
// 基础构造器 / Theme Builder
// ============================================================================

/// 构造一个主题字典 / Build a theme dictionary
///
/// 所有参数都有默认值（Typst 中无默认值的参数只能按位置传参），
/// 因此可以用 `make-theme(primary: ..., secondary: ...)` 这样可读的写法调用。
///
/// 参数 / Parameters:
/// - `primary` / `secondary` / `tertiary`: 主色、次色、第三色（`primary` 必填）
/// - `primary-light` / `primary-dark`: 主色的浅色/深色版本（默认由 `primary` 派生）
/// - `accent`: 强调色（默认与 `primary` 相同）
/// - `highlight`: 高亮色（默认与 `primary` 相同）
/// - `background`: 背景色（写入 `neutral-lightest`，默认白色）
/// - `text`: 正文颜色（写入 `neutral-darkest`，默认 80% 黑）
#let make-theme(
  primary: auto,
  primary-light: auto,
  primary-dark: auto,
  secondary: auto,
  tertiary: auto,
  accent: auto,
  highlight: auto,
  background: white,
  text: black.transparentize(20%),
) = {
  assert(primary != auto, message: "make-theme: primary is required")
  let secondary = if secondary == auto { primary.lighten(20%) } else { secondary }
  let tertiary = if tertiary == auto { secondary.lighten(20%) } else { tertiary }
  (
    primary: primary,
    primary-light: if primary-light == auto { primary.lighten(15%) } else { primary-light },
    primary-dark: if primary-dark == auto { primary.darken(20%) } else { primary-dark },
    secondary: secondary,
    tertiary: tertiary,
    accent: if accent == auto { primary } else { accent },
    highlight: if highlight == auto { primary } else { highlight },
    // 与 Touying 的语义色对齐
    neutral-lightest: background,
    neutral-darkest: text,
  )
}

// ============================================================================
// 内置主题 / Built-in Themes
// ============================================================================

/// 默认蓝色主题（中国科学院风格）
#let theme-ucas = make-theme(
  primary: rgb("#174994"),
  primary-light: rgb("#1f5db9"),
  primary-dark: rgb("#0d2d5c"),
  secondary: rgb("#1f5db9"),
  tertiary: rgb("#1b67da"),
)

/// 典雅绿色主题
#let theme-elegant-green = make-theme(
  primary: rgb("#2d6a4f"),
  primary-light: rgb("#40916c"),
  primary-dark: rgb("#1b4332"),
  secondary: rgb("#52b788"),
  tertiary: rgb("#74c69d"),
  highlight: rgb("#40916c"),
  background: rgb("#f7fdf9"),
)

/// 现代紫色主题
#let theme-modern-purple = make-theme(
  primary: rgb("#6a4c93"),
  primary-light: rgb("#8661c1"),
  primary-dark: rgb("#4a3266"),
  secondary: rgb("#9d84b7"),
  tertiary: rgb("#b8a9c9"),
  highlight: rgb("#8661c1"),
  background: rgb("#faf8ff"),
)

/// 活力橙色主题
#let theme-vibrant-orange = make-theme(
  primary: rgb("#d9534f"),
  primary-light: rgb("#e76f51"),
  primary-dark: rgb("#b23a36"),
  secondary: rgb("#f4a261"),
  tertiary: rgb("#e9c46a"),
  highlight: rgb("#e76f51"),
  background: rgb("#fff8f5"),
)

/// 深沉灰蓝主题
#let theme-deep-slate = make-theme(
  primary: rgb("#264653"),
  primary-light: rgb("#2a9d8f"),
  primary-dark: rgb("#1a2f38"),
  secondary: rgb("#287271"),
  tertiary: rgb("#4a7c7f"),
  highlight: rgb("#2a9d8f"),
)

/// 清新天蓝主题
#let theme-sky-blue = make-theme(
  primary: rgb("#0077b6"),
  primary-light: rgb("#00b4d8"),
  primary-dark: rgb("#03045e"),
  secondary: rgb("#0096c7"),
  tertiary: rgb("#48cae4"),
  highlight: rgb("#00b4d8"),
)

/// 专业红色主题
#let theme-professional-red = make-theme(
  primary: rgb("#9d0208"),
  primary-light: rgb("#d00000"),
  primary-dark: rgb("#6a040f"),
  secondary: rgb("#dc2f02"),
  tertiary: rgb("#e85d04"),
  highlight: rgb("#d00000"),
)

// ============================================================================
// 辅助函数 / Helper Functions
// ============================================================================

/// 从主色派生一个自定义颜色主题 / Create a custom theme from a primary color
///
/// 参数 / Parameters:
/// - `primary`: 主色调
/// - `secondary`: 次要颜色（可选，默认为主色调的浅色版本）
/// - `tertiary`: 第三颜色（可选，默认为次要颜色的浅色版本）
/// - `text`: 文字颜色（可选，默认为深灰色）
/// - `background`: 背景颜色（可选，默认为白色）
///
/// 返回 / Returns:
/// - 完整的颜色主题对象
#let create-custom-theme(
  primary: auto,
  secondary: auto,
  tertiary: auto,
  text: black.transparentize(20%),
  background: white,
) = {
  assert(primary != auto, message: "create-custom-theme: primary is required")
  let sec = if secondary == auto { primary.lighten(20%) } else { secondary }
  let ter = if tertiary == auto { sec.lighten(20%) } else { tertiary }
  make-theme(
    primary: primary,
    primary-light: primary.lighten(15%),
    primary-dark: primary.darken(20%),
    secondary: sec,
    tertiary: ter,
    highlight: primary.lighten(10%),
    background: background,
    text: text,
  )
}

// ============================================================================
// 使用示例 / Usage Examples
// ============================================================================
/* 
在 main.typ 中使用预定义主题：

#import "color-themes.typ": theme-elegant-green

#show: university-theme.with(
  colors: theme-elegant-green,
  config-info(...),
)

---

只覆盖部分颜色（与默认配色深合并）：

#show: university-theme.with(
  colors: (primary: rgb("#8b0000"), highlight: rgb("#cd5c5c")),
  config-info(...),
)

---

创建自定义主题：

#import "color-themes.typ": create-custom-theme

#let my-theme = create-custom-theme(
  primary: rgb("#8b0000"),
  secondary: rgb("#cd5c5c"),
)

#show: university-theme.with(colors: my-theme, config-info(...))
*/
