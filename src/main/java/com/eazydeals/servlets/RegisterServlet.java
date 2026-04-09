package com.eazydeals.servlets;

import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import com.eazydeals.dao.UserDao;
import com.eazydeals.entities.Message;
import com.eazydeals.entities.User;
import com.eazydeals.helper.ConnectionProvider;

public class RegisterServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
		response.sendRedirect("register.jsp");
	}

	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
		HttpSession session = request.getSession();
		String name = request.getParameter("user_name");
		String email = request.getParameter("user_email");
		String password = request.getParameter("user_password");
		String phone = request.getParameter("user_phone");
		String gender = request.getParameter("user_gender");
		String address = request.getParameter("user_address");
		String city = request.getParameter("user_city");
		String pincode = request.getParameter("user_pincode");
		String state = request.getParameter("user_state");

		if (name == null || name.trim().isEmpty() || email == null || email.trim().isEmpty()
				|| password == null || password.trim().isEmpty() || gender == null || gender.trim().isEmpty()) {
			Message message = new Message("Please fill all required fields.", "error", "alert-danger");
			session.setAttribute("message", message);
			response.sendRedirect("register.jsp");
			return;
		}

		UserDao userDao = new UserDao(ConnectionProvider.getConnection());
		if (userDao.isEmailExists(email)) {
			Message message = new Message("Email already registered.", "error", "alert-danger");
			session.setAttribute("message", message);
			response.sendRedirect("register.jsp");
			return;
		}

		if (phone != null && !phone.trim().isEmpty() && userDao.isPhoneExists(phone)) {
			Message message = new Message("Phone already registered.", "error", "alert-danger");
			session.setAttribute("message", message);
			response.sendRedirect("register.jsp");
			return;
		}

		User user = new User(name.trim(), email.trim(), password.trim(),
				phone == null ? null : phone.trim(), gender.trim(),
				address == null ? null : address.trim(), city == null ? null : city.trim(),
				pincode == null ? null : pincode.trim(), state == null ? null : state.trim());

		if (userDao.saveUser(user)) {
			Message message = new Message("Registration successful. Please login.", "success", "alert-success");
			session.setAttribute("message", message);
			response.sendRedirect("login.jsp");
		} else {
			Message message = new Message("Registration failed. Please try again.", "error", "alert-danger");
			session.setAttribute("message", message);
			response.sendRedirect("register.jsp");
		}
	}

}
