#import "@preview/touying:0.8.0": *
#import "../theme.typ": *

// 提示框组件示例 / Callout components showcase
//
// 编译：typst compile --root . examples/callouts.typ

#show: university-theme.with(
  config-info(
    title: [提示框组件示例],
    author: [Callout Demo],
    institution: [Touying UCAS Theme],
    date: [2026.1.1],
    logo: image("../assets/vi/UCAS/ucas-emblem.png"),
    logo-header: image("../assets/vi/UCAS/ucas-emblem.png"),
  ),
)

#title-slide()

= 组件示例
== 六种内置提示框
#slide[
  #grid(
    columns: (1fr, 1fr),
    gutter: 0.8em,
    note(title: [补充说明])[默认使用主题的 primary 色，适合补充说明。],
    tip(title: [实用技巧])[使用 success 色，适合操作建议、经验技巧。],
    warning(title: [易错点])[使用 warning 色，适合提醒风险与易错点。],
    important(title: [关键结论])[使用 error 色，适合强调关键结论。],
    example(title: [使用示例])[使用 tertiary 色，适合举例说明。],
    conclusion(title: [本页小结])[使用 primary-dark 色，适合收束一段论述。],
  )
]

== 自定义与动画
#slide[
  #callout(
    kind: "note",
    title: [自定义颜色],
    color: rgb("#7a5af8"),
  )[可以通过 `color:` 参数覆盖强调色，框内也支持 `#pause` 等动画。]

  #v(0.6em)
  #note[默认不加标签、不显示标题，只有内容。]

  #v(0.6em)
  #grid(
    columns: (1fr, 1fr),
    gutter: 0.8em,
    tip(label: true)[label: true 时显示内置标签“提示”。],
    important(label: [自定义标签])[label 也可以传自定义内容。],
  )

  #v(0.6em)
  #important(title: [分步出现])[
    第一步先出现。#pause
    第二步随后出现。
  ]
]
