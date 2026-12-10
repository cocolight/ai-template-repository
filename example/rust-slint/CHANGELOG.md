# Changelog

本项目遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 与
[语义化版本](https://semver.org/lang/zh-CN/)。

## [Unreleased]

### Added

- 计数持久化（落盘）：见 `ROADMAP.md` 第 3 行
- 深色主题切换：见 `ROADMAP.md` 第 4 行

## [0.1.0] - 2026-12-08

### Added

- 计数加减：界面只发 `increment(delta)`，计数运算在 Rust 侧 `step`，规格见 `.agents/specs/counter.md`（已 baseline）
