# Villode OS Roadmap

## Phase 1 — 可启动开发镜像

- [x] 基于官方 ArchISO releng profile
- [x] Villode Live 用户与 greetd 自动登录
- [x] Hyprland、网络、音频、输入法和基础应用
- [x] 锁定并离线携带 Villode 组件源码
- [x] Live 欢迎页和 Archinstall 入口
- [x] 目标系统部署脚本
- [ ] 完成第一次 ISO 构建
- [ ] 完成 UEFI QEMU 启动测试

## Phase 2 — 完整安装体验

- [ ] 图形磁盘选择与安装前检查
- [ ] Btrfs/ext4、全盘加密和 Swap 选项
- [ ] 用户、时区、语言和键盘设置
- [ ] NVIDIA/AMD/Intel 驱动检测
- [ ] 安装失败后的事务回滚和日志导出
- [ ] 安装完成页与重启

## Phase 3 — 软件仓库与发布

- [ ] Villode 签名密钥
- [ ] `villode-core`、`villode-desktop-meta` 等 Pacman 包
- [ ] HTTPS 软件仓库与镜像
- [ ] ISO 自动构建、校验和与签名
- [ ] 每周启动测试和每月快照 ISO
- [ ] 安全公告与生命周期说明

## Phase 4 — 稳定版

- [ ] 多显示器、HiDPI 和混合 GPU 测试矩阵
- [ ] 实机休眠、蓝牙、打印和触摸板测试
- [ ] 无障碍与英文安装界面
- [ ] 故障恢复介质和离线修复
- [ ] 公开稳定下载与升级文档
