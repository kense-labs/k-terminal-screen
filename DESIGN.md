# 屏幕缓冲设计

## 责任范围

在终端界面场景中处理终端尺寸和输入字节，仅负责屏幕缓冲，向调用方交付字符单元及操作。同领域的其他功能保持独立，见[职责分工](https://github.com/kense-labs/kense/tree/main/ecosystem/tracks/terminal.md)。

## 技术路径

- 建议采用独立设计。先核对 ktui 已提供的能力，记录可以直接复用的接口和缺口。
- 依赖评审建议为「[k-cli-args](https://github.com/kense-labs/k-cli-args)」。这些引用只用于设计评审，不代表运行时依赖。
- 调用 `write_cell` 时的约束为「截断转义序列不得破坏后续内容」。资源的归属、失败后的状态和释放时机须写入实现说明。

## 首版完成条件

提交最小调用示例，独立运行[验收用例](ACCEPTANCE.md)，记录 K 编译器版本、平台和失败输出。完成后在主仓库更新成熟度。
