# 第三方依赖许可证记录（THIRD-PARTY）

本项目直接引入的依赖与许可证。新增依赖时在此追加一行。

| 依赖 | 版本 | 许可证（SPDX） | 用途 | 是否随分发 | 备注 |
|---|---|---|---|---|---|
| slint | 1.18.1（`Cargo.toml` 声明 1.8、允许 <2） | GPL-3.0-only OR LicenseRef-Slint-Royalty-free-2.0 OR LicenseRef-Slint-Software-3.0 | 桌面 UI 运行时 | 是（静态链接进二进制） | 三选一：GPL-3.0、Slint 免版税许可、Slint 商业许可。本项目按 GPL-3.0 使用，分发前须确认所选许可的义务 |
| slint-build | 1.18.1 | 同上 | 编译 `.slint` 并生成 Rust 绑定 | 否 | 仅构建期 |
