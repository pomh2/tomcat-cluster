<%
try {
    javax.naming.Context initCtx = new javax.naming.InitialContext();
    javax.sql.DataSource ds = (javax.sql.DataSource) initCtx.lookup("java:comp/env/jdbc/shopDB");
    java.sql.Connection conn = ds.getConnection();
    conn.close();
    response.setStatus(200);
    out.print("OK");
} catch (Exception e) {
    response.setStatus(503);
    out.print("FAIL: " + e.getMessage());
}
%>
