# FlareSolverr 专用安全维护镜像

基于 [FlareSolverr/FlareSolverr](https://github.com/FlareSolverr/FlareSolverr) 的容器安全维护构建，保留上游应用并更新浏览器及系统包。非官方发布，目前仅支持 linux/amd64。

- 应用上游固定：FlareSolverr 3.5.2，基础镜像 digest 见 Dockerfile。
- 浏览器与驱动：Google Chrome for Testing / ChromeDriver **159.0.8154.59**，必须成对更新。
- 在构建层更新 Debian 安全包；不在活容器内 apt 升级，不 docker commit。
- 已实测：独立容器启动、`request.get https://example.com/` 返回 200、正文与 Chrome159 UA；生产切换后重复通过。
- 部署验证保留了现有配置卷，其他关联服务未重建。
- 镜像标签：`flaresolverr-maintenance:3.5.2-cft159-20261209`。
- Google 官方浏览器与配套驱动下载，版本固定；上游基础镜像使用完整 digest。

## 构建与更新

在受控 Linux Docker 主机执行：

```sh
docker build --pull=false --progress=plain -t flaresolverr-maintenance:3.5.2-cft159-20261209 .
```

基础 digest 和 CFT 版本固定，但 apt 使用实时仓库，所以重新构建会产生新镜像；不要称为字节级可复现。后续须重新核对厂商安全公告及浏览器/驱动版本，并用独立测试容器验证再更新生产。

## 回滚

部署前备份 Compose、配置和实际旧镜像 ID。回滚使用实际旧镜像 ID，不能直接恢复可能已变化的浮动 latest。只重建本服务，保留现有挂载。不要将无鉴权的浏览器代理直接开放到公网。

GitHub Actions 在 main 的构建文件更新或手动触发时，先构建并执行真实浏览器请求测试，通过后发布到 **GitHub Packages / GHCR**：

```sh
docker pull ghcr.io/jiemo9527/flaresolverr-maintenance:latest
```

同时发布 `sha-<完整提交SHA>` 标签用于追踪。当前仅 linux/amd64；不自动更新生产服务，不设定时更新任务。

## 上游与许可

上游应用归 FlareSolverr 项目所有，遵循其 MIT 许可；Chrome for Testing、ChromeDriver 与其他依赖各自适用其许可。本项目不重新授权这些组件。
