<%
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    java.sql.Connection conn = java.sql.DriverManager.getConnection("jdbc:mysql://host.docker.internal:6033/shop?useSSL=false&allowPublicKeyRetrieval=true&cachePrepStmts=false&useServerPrepStmts=false", "appuser", "app123");
    conn.close();
    response.setStatus(200);
    out.print("OK");
} catch (Exception e) {
    response.setStatus(503);
    out.print("FAIL: " + e.getMessage());
}
%>
