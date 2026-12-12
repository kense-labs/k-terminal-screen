# 有限域契约验证

- 实现提交 `b3d7fb0b4d6774d4b9e6075efc841e93b7329dca`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为1–120 列、1–40 行的屏幕。复用固定版本纯 K Unicode 16 宽度数据，单次接受一个正宽度标量、方向键或 SGR 左键按下。宽字符占两个格子，窗口缩小时清理被截断字符。帧边界由调用者提供，不支持组合字簇、自动换行和全套终端控制。
- [独立判据及枚举](model.k) 生成 240 个观察值，期望为真的有 36 个，为假的有 204 个。
- 输入边界为1–6 列单行，位置 0–7，ASCII、汉字、截断转义、截断 UTF-8 和多字符五类输入。逐格对照码点和延续标记，拒绝时检查空格和光标。窗口调整、鼠标和覆盖延续格见端到端。
- 契约文件 SHA-256 为 `0416b7e51e7664238b8fecb129d451d2aed94114c3bac76f08983117bcbe24fb`。

## 结果

```text
states: 479 generated, 240 distinct, 0 left on queue, depth 2
actions (times enabled): Done=239 Evaluate=239
VERDICT: PASS
states: 481 generated, 241 distinct, 0 left on queue, depth 2
actions (times enabled): Done=240 Evaluate=240
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `x + width > s.w` 改为 `x + width >= s.w` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
