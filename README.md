# Gorse 推荐系统 for Lazycat 平台

本项目将 Gorse（一个开源的推荐系统引擎）移植到 Lazycat 平台，用户可以在 Lazycat 上一键部署这个强大的推荐系统服务。

## 项目简介

Gorse 是一个用 Go 语言编写的开源推荐系统引擎，它提供了完整的推荐系统解决方案，包括数据导入、模型训练、推荐生成和 API 服务等功能。通过 Lazycat 平台，您可以快速部署和使用 Gorse 推荐系统。

## 主要功能

- **多种推荐算法**：支持协同过滤、矩阵分解、factorization machines 等多种推荐算法
- **RESTful API**：提供完整的 REST API，方便集成到各种应用中
- **实时推荐**：支持实时数据更新和推荐结果生成
- **分布式架构**：支持横向扩展，可处理大规模数据
- **多数据源支持**：支持 MySQL、PostgreSQL、MongoDB、Redis 等多种数据存储
- **可视化仪表板**：内置 Web 管理界面，方便监控和管理
- **自动化模型训练**：支持定时自动训练和更新推荐模型
- **A/B 测试**：内置实验功能，方便进行推荐效果评估

## 快速开始

### 前置要求

- Make
- Git
- lzc-cli (通过 `npm install -g @lazycatcloud/lzc-cli` 安装)

### 常用命令

```bash
make help       # 查看帮助信息
make info       # 查看项目信息
make clean      # 清理构建文件
make lpk        # 构建 Lazycat 部署包
make deploy     # 部署到 Lazycat 平台
make uninstall  # 从 Lazycat 平台卸载
```

## 本地开发

### 使用 Docker Compose

本项目包含完整的 Docker Compose 配置，可以在本地快速启动 Gorse 服务栈。

#### 配置文件说明

- `docker-compose.yml`: 从 Gorse 官方仓库复制并适配（获取时间：2024-05-24），支持环境变量配置
- `.env`: 环境变量配置文件，包含数据库凭证等敏感信息
- `config/config.toml`: Gorse 主配置文件，从官方仓库复制（获取时间：2024-05-24）
- `docker-run.sh`: Docker Compose 启动脚本，自动设置平台兼容性

#### 前置要求

1. Docker Engine 20.10+ 及 `docker compose` 命令
2. 确保以下端口可用：`3306`、`6379`、`8086-8089`
3. `docker-run.sh` 具有执行权限（已预设）

#### 使用步骤

1. 检查并修改 `.env` 文件中的配置（如数据库凭证等）
2. （可选）编辑 `config/config.toml` 自定义 Gorse 配置
3. 启动服务：`./docker-run.sh up -d`
4. 查看日志：`./docker-run.sh logs -f master`
5. 停止服务：`./docker-run.sh down`（添加 `-v` 参数可同时删除数据卷）

#### 注意事项

- 配置文件与上游保持一致，便于跟踪官方更新
- 支持切换到 PostgreSQL、MongoDB 或 ClickHouse（取消 `docker-compose.yml` 中相应部分的注释，并更新 `.env` 中的 `GORSE_DATA_STORE`）
- 所有命令通过 `docker-run.sh` 执行时会自动使用 `linux/amd64` 平台

## 致谢

- 感谢 [Gorse](https://github.com/gorse-io/gorse) 开发团队创造了这个优秀的开源推荐系统引擎
- 感谢所有为 Gorse 项目贡献代码的开源社区成员
- 感谢 Lazycat 平台提供的便捷部署能力

## 版权说明

- 本项目配置文件采用 Apache License 2.0 许可证
- Gorse 软件本身采用 Apache License 2.0 许可证

## 相关链接

- Gorse 官方网站：https://gorse.io
- Gorse GitHub 仓库：https://github.com/gorse-io/gorse
- Gorse 文档：https://gorse.io/docs
- Lazycat 平台：https://lazycat.cloud
