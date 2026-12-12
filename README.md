# k-terminal-screen

K1241 · 屏幕缓冲 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

1–120 列、1–40 行的屏幕。复用固定版本纯 K Unicode 16 宽度数据，单次接受一个正宽度标量、方向键或 SGR 左键按下。宽字符占两个格子，窗口缩小时清理被截断字符。帧边界由调用者提供，不支持组合字簇、自动换行和全套终端控制。

## 使用与验证

在消费项目运行 `k add kense-labs/k-terminal-screen` 和 `k lock`，然后在源码中使用 `import terminal_screen;`。

[实现](terminal_screen.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

1–6 列单行，位置 0–7，ASCII、汉字、截断转义、截断 UTF-8 和多字符五类输入。逐格对照码点和延续标记，拒绝时检查空格和光标。窗口调整、鼠标和覆盖延续格见端到端。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
