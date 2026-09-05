# Nginx + Tomcat 集群 + HTTPS + 动静分离

基于 **Docker Compose** 的 Nginx 反向代理 + 双 Tomcat 集群，实现负载均衡、故障转移、HTTPS 加密与动静分离。

> 关联项目：[ops-scripts](https://github.com/pomh2/ops-scripts) 提供后端 MySQL 主从 + ProxySQL 读写分离，本项目的监控面板通过 JDBC 连接池读取商品数据做演示。

## 架构

```
客户端 ──▶ Nginx :80 / :443（HTTPS）
              │ 加权轮询 + 故障转移
              ├─▶ Tomcat-1 :8081 ──┐
              └─▶ Tomcat-2 :8082 ──┤（JDBC 连接池 → ProxySQL:6033 → MySQL 从库）
                                    └─▶ 监控面板展示商品/订单数据
```

## 技术点

- **Nginx**：反向代理 + 加权轮询（weight=1:1）+ 故障转移（`max_fails=3 fail_timeout=30s`）
- **HTTPS**：自签名证书，TLSv1.2 / TLSv1.3
- **动静分离**：静态资源（`.jpg/.png/.css/.js` 等）由 Nginx 直接返回，动态请求转发 Tomcat
- **Tomcat 9**：JDK 11 + JVM G1GC + JDBC 连接池 + `health.jsp` 健康检查
- **健康检查**：`/health-t1`、`/health-t2` 分别探测两台 Tomcat（200/503）

## 文件结构

| 文件 | 作用 |
|------|------|
| `docker-compose.yml` | 编排 Tomcat×2 + Nginx（80/443） |
| `Dockerfile` | Tomcat 镜像：JVM 参数 + JDBC 驱动 + 健康检查 |
| `nginx/nginx.conf` | 负载均衡 + 静态资源直连 + HTTPS + 超时配置 |
| `nginx-html/index.html` | Nginx 直连的静态首页 |
| `ssl/server.crt` `server.key` | HTTPS 自签名证书 |
| `webapps/ROOT/index.jsp` | 运维监控面板：数据库连接 + 当前服务器 |
| `webapps/ROOT/health.jsp` | 健康检查端点（Tomcat→MySQL 全链路） |
| `webapps/ROOT/META-INF/context.xml` | Tomcat JDBC 连接池（指向 ProxySQL:6033） |

## 启动

```bash
docker compose up -d --build
```

## 验证

```bash
# 静态首页（Nginx 直连）
curl -s http://localhost/

# 健康检查（返回 OK / FAIL）
curl http://localhost/health-t1
curl http://localhost/health-t2

# 监控面板（显示商品/订单总数 + 当前服务器）
curl -s http://localhost/ | grep -E "商品总数|当前服务器"

# 故障转移：停掉 tomcat1，请求仍由 tomcat2 承接（面板「当前服务器」变化）
docker stop tomcat1
curl -s http://localhost/ | grep -E "当前服务器"
docker start tomcat1
```

> 说明：`index.jsp` 的数据库连接指向 `host.docker.internal:6033`（ProxySQL），需先按 [ops-scripts](https://github.com/pomh2/ops-scripts) 启动 MySQL 主从，否则监控面板显示「连接失败」。
