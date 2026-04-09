package com.eazydeals.helper;

import java.sql.Connection;
import java.sql.DriverManager;
import jakarta.servlet.http.HttpServlet;

public class ConnectionProvider extends HttpServlet{
	
	private static final long serialVersionUID = 1L;
	private static Connection connection;

	public static Connection getConnection() {

		try {
			if (connection == null) {
				Class.forName("com.mysql.cj.jdbc.Driver");
				String url = System.getenv().getOrDefault(
						"EAZYDEALS_DB_URL",
						"jdbc:mysql://localhost:3306/eazydeals?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
				);
				String user = System.getenv().getOrDefault("EAZYDEALS_DB_USER", "root");
				String pass = System.getenv().getOrDefault("EAZYDEALS_DB_PASS", "sql123");
				connection = DriverManager.getConnection(url, user, pass);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return connection;
	}

}
