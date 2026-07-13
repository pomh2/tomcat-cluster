FROM tomcat:9.0-jdk11

# MySQL JDBC 驱动
ADD https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/8.0.33/mysql-connector-j-8.0.33.jar /usr/local/tomcat/lib/

# 删默认应用，部署我们的
RUN rm -rf /usr/local/tomcat/webapps/ROOT
COPY webapps/ROOT /usr/local/tomcat/webapps/ROOT

# 生产级 JVM 参数
ENV CATALINA_OPTS="-server -Xms512m -Xmx1024m -XX:+UseG1GC -XX:MaxGCPauseMillis=200"
#Docker 内置健康检查--定期调health.jsp 确认 Tomcat+MySQL 全链路通
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
   CMD curl -f http://localhost:8080/health.jsp || exit 1
