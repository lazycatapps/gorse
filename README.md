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

## 数据导入和推荐触发

### 导入示例数据

项目提供了 `import-sample-data.sh` 脚本用于导入测试数据：

```bash
# 修改脚本中的 BASE_URL 为实际的服务地址
export BASE_URL="http://localhost:8087"
./import-sample-data.sh
```

脚本会导入：
- 用户数据（通过 `/api/users` 接口）
- 物品数据（通过 `/api/items` 接口）
- 交互反馈数据（通过 `/api/feedback` 接口）

### 触发推荐计算的三种方式

#### 方式 1: 使用 API 手动触发（推荐）

导入数据后，可以通过 API 立即触发模型训练和推荐生成：

```bash
# 触发模型训练
curl -X POST "http://localhost:8088/api/dashboard/tasks/fit"

# 触发推荐生成
curl -X POST "http://localhost:8088/api/dashboard/tasks/recommend"
```

**优点**: 按需触发，资源利用率高，无需等待
**适用场景**: 数据批量导入后需要立即生成推荐结果

#### 方式 2: 调整配置缩短检查周期

修改 `config/config.toml` 中的时间参数：

```toml
[recommend.collaborative]
# 模型训练周期（默认 60m，可改为 5m）
model_fit_period = "5m"

[recommend.offline]
# 推荐检查周期（默认 1m，可改为 30s）
check_recommend_period = "30s"
```

**优点**: 自动化程度高，更快响应新数据
**缺点**: 增加 CPU 和内存消耗
**适用场景**: 数据持续导入，需要快速响应

#### 方式 3: 重启 Master 服务

```bash
./docker-run.sh restart master
```

**优点**: 简单直接，立即触发所有检查
**缺点**: 服务短暂中断
**适用场景**: 首次导入数据或大批量数据导入后

### 为什么导入数据后需要触发?

Gorse 的推荐计算采用定时任务机制：

- **启动时主动检查**: Master 服务启动时会立即扫描数据库并触发模型训练
- **运行时被动等待**: 运行中的 Master 依赖定时器轮询，默认配置下：
  - 模型训练周期: 60 分钟（`model_fit_period`）
  - 推荐检查周期: 1 分钟（`check_recommend_period`）
- **无主动推送**: 目前 Gorse 没有实现"数据导入后立即通知 Master"的机制

因此，导入数据后如果不手动触发，需要等待最长 60 分钟才会开始模型训练。

### 配置文件关键参数说明

在 `config/config.toml` 中的重要配置：

| 参数 | 默认值 | 说明 |
|------|--------|------|
| `model_fit_period` | 60m | 模型训练周期 |
| `model_search_period` | 360m | AutoML 模型搜索周期 |
| `check_recommend_period` | 1m | 检查用户推荐的周期 |
| `refresh_recommend_period` | 24h | 刷新非活跃用户推荐的周期 |
| `cache_expire` | 72h | 推荐结果缓存有效期 |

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
