
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>Shop 运维监控</title>
<style>
body{font-family:Arial;margin:40px;background:#f5f5f5}
.card{background:#fff;border-radius:8px;padding:20px;margin:10px 0;box-shadow:0 2px 4px rgba(0,0,0,0.1)}
.green{color:#22c55e}.red{color:#ef4444}.gray{color:#6b7280}
.badge{display:inline-block;padding:4px 12px;border-radius:12px;font-size:12px;font-weight:bold}
.badge-green{background:#dcfce7;color:#16a34a}
.badge-red{background:#fef2f2;color:#dc2626}
</style></head>
<body>
<h1>Shop 运维监控面板</h1>

<div class="card">
<strong>数据库连接：</strong>
<%
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection conn = DriverManager.getConnection("jdbc:mysql://host.docker.internal:6033/shop?useSSL=false&allowPublicKeyRetrieval=true&cachePrepStmts=false&useServerPrepStmts=false", "appuser", "app123");

    Statement stmt = conn.createStatement();
    ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM products");
    rs.next(); int pCount = rs.getInt(1);
    rs = stmt.executeQuery("SELECT COUNT(*) FROM orders");
    rs.next(); int oCount = rs.getInt(1);
    conn.close();
%>
<span class="badge badge-green">主库连接正常</span>
<p>商品总数：<b><%= pCount %></b> | 订单总数：<b><%= oCount %></b></p>
<%
} catch (Exception e) {
%>
<span class="badge badge-red">连接失败</span>
<p class="red"><%= e.getMessage() %></p>
<%
}
%>
</div>

<div class="card">
<strong>当前服务器：</strong>
<span class="badge badge-green"><%= System.getProperty("server.name", request.getLocalAddr() + ":" + request.getLocalPort()) %></span>
<p>Jedis 连接池 ID：<code><%= session.getId() %></code></p>
</div>
</body>
</html>
