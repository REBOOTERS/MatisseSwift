# CLAUDE.md

## 执行规则

**直接执行，不需要询问确认：**
- 所有编译/构建命令：`xcodebuild`, `swift build`, `gradle`, `npm run build` 等
- 所有只读/非破坏性命令：`ls`, `find`, `grep`, `cat`, `read`, `xcodebuild -list`, `swift package resolve` 等列出信息、检查状态、读取文件的命令

**需要确认后才执行：**
- 修改文件、编辑代码（Edit/Write）
- 删除文件/目录
- 推送到 git、发布、向外发送数据
- 安装依赖、全局配置修改等可能改变系统状态的操作

**严格遵守：对于编译相关和非写操作命令，直接运行，不要弹权限请求。**
