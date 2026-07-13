# Nginx + Tomcat 集群 + MySQL 主从 生产级项目

## 架构

Nginx :80（负载均衡）→ Tomcat-1 :8081 + Tomcat-2 :8082 → MySQL 主库 :3307 + 从库 :3308

## 技术栈

- **Nginx**：反向代理 + 加权轮询 + 故障转移（max_fails=3 fail_timeout=30s）
- **Tomcat 9**：JDK 11 + JVM G1GC + JDBC 连接池 + Docker HEALTHCHECK
- **MySQL 8.0**：主从复制 + SSL 加密 + GTID 自动恢复 + ProxySQL 读写分离
- **监控**：Shell 全链路巡检脚本 + Docker 内置健康检查

## 文件结构

| 文件 | 作用 |
|------|------|
| `docker-compose.yml` | 三台容器编排（Tomcat×2 + Nginx） |
| `Dockerfile` | Tomcat 镜像：JVM 参数 + JDBC 驱动 + 健康检查 |
| `nginx/nginx.conf` | 负载均衡 + 静态资源缓存 + 超时配置 |
| `webapps/ROOT/index.jsp` | 监控面板：数据库连接 + 服务器信息 |
| `webapps/ROOT/health.jsp` | 健康检查端点：Tomcat→MySQL 全链路 |
| `webapps/ROOT/META-INF/context.xml` | Tomcat JDBC 连接池配置 |

## 启动

docker-compose up -d --build

## 验证

curl http://localhost:8081/health.jsp
curl http://localhost:8082/health.jsp
curl -s http://localhost/ | grep 商品总数
docker stop tomcat1 && curl -s http://localhost/ | grep 172.19
