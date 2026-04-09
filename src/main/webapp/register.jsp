<%@ page language="java" contentType="text/html; charset=ISO-8859-1"
	pageEncoding="ISO-8859-1"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="ISO-8859-1">
<title>Register</title>
<%@include file="Components/common_css_js.jsp"%>
<style>
label {
	font-weight: bold;
}
</style>
</head>
<body>
	<%@include file="Components/navbar.jsp"%>

	<div class="container-fluid">
		<div class="row mt-4">
			<div class="col-md-8 offset-md-2">
				<div class="card">
					<div class="card-body px-4">
						<div class="container text-center mb-2">
							<img src="Images/logo.png.png" style="max-width: 70px;" class="img-fluid" alt="Animeworld Logo">
						</div>
						<div class="container text-center">
							<img src="Images/register.png" style="max-width: 120px;" class="img-fluid">
						</div>
						<h3 class="text-center">Create Account</h3>
						<%@include file="Components/alert_message.jsp"%>

						<form action="RegisterServlet" method="post">
							<div class="row">
								<div class="col-md-6 mb-3">
									<label class="form-label">Full Name</label>
									<input type="text" name="user_name" class="form-control" required>
								</div>
								<div class="col-md-6 mb-3">
									<label class="form-label">Email</label>
									<input type="email" name="user_email" class="form-control" required>
								</div>
								<div class="col-md-6 mb-3">
									<label class="form-label">Password</label>
									<input type="password" name="user_password" class="form-control" required>
								</div>
								<div class="col-md-6 mb-3">
									<label class="form-label">Phone</label>
									<input type="text" name="user_phone" class="form-control">
								</div>
								<div class="col-md-6 mb-3">
									<label class="form-label">Gender</label>
									<select name="user_gender" class="form-select" required>
										<option value="">--Select--</option>
										<option value="Male">Male</option>
										<option value="Female">Female</option>
										<option value="Other">Other</option>
									</select>
								</div>
								<div class="col-md-6 mb-3">
									<label class="form-label">Address</label>
									<input type="text" name="user_address" class="form-control">
								</div>
								<div class="col-md-4 mb-3">
									<label class="form-label">City</label>
									<input type="text" name="user_city" class="form-control">
								</div>
								<div class="col-md-4 mb-3">
									<label class="form-label">Pincode</label>
									<input type="text" name="user_pincode" class="form-control">
								</div>
								<div class="col-md-4 mb-3">
									<label class="form-label">State</label>
									<input type="text" name="user_state" class="form-control">
								</div>
							</div>
							<div class="text-center">
								<button type="submit" class="btn btn-outline-primary me-3">Register</button>
							</div>
						</form>
					</div>
				</div>
			</div>
		</div>
	</div>
</body>
</html>