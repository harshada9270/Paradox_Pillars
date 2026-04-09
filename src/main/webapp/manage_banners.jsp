<%@page import="java.io.File"%>
<%@page import="java.util.Arrays"%>
<%@page import="java.util.Comparator"%>
<%@page import="com.eazydeals.entities.Message"%>
<%@ page language="java" contentType="text/html; charset=ISO-8859-1"
	pageEncoding="ISO-8859-1"%>
<%@page errorPage="error_exception.jsp"%>
<%
Admin activeAdmin = (Admin) session.getAttribute("activeAdmin");
if (activeAdmin == null) {
	Message message = new Message("You are not logged in! Login first!!", "error", "alert-danger");
	session.setAttribute("message", message);
	response.sendRedirect("adminlogin.jsp");
	return;
}
String bannerDirPath = application.getRealPath("/Images/banners");
File bannerDir = new File(bannerDirPath);
File[] bannerFiles = bannerDir.exists() ? bannerDir.listFiles((dir, name) -> name.toLowerCase().matches(".*\\.(png|jpe?g|gif|webp)")) : new File[0];
boolean hasBanners = bannerFiles != null && bannerFiles.length > 0;
if (hasBanners) {
	Arrays.sort(bannerFiles, Comparator.comparing(File::getName));
}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="ISO-8859-1">
<title>Manage Banners</title>
<%@include file="Components/common_css_js.jsp"%>
</head>
<body>
	<%@include file="Components/navbar.jsp"%>
	<%@include file="Components/alert_message.jsp"%>

	<div class="container-fluid px-3 py-3">
		<div class="row">
			<div class="col-md-5">
				<div class="card mb-3">
					<div class="card-body">
						<h4 class="card-title">Add New Banner</h4>
						<p class="text-secondary mb-2">Recommended size: 1920x480 px (wide landscape).</p>
						<form action="AddOperationServlet" method="post" enctype="multipart/form-data">
							<input type="hidden" name="operation" value="addBanner">
							<div class="mb-3">
								<label class="form-label">Choose image</label>
								<input type="file" name="banner_img" accept="image/*" class="form-control" required>
							</div>
							<button type="submit" class="btn btn-primary">Upload</button>
						</form>
					</div>
				</div>
			</div>
			<div class="col-md-7">
				<div class="card orders-table">
					<div class="card-body">
						<h4 class="card-title mb-3">Existing Banners</h4>
						<%
						if (hasBanners) {
						%>
						<div class="d-flex justify-content-end mb-2">
							<form action="AddOperationServlet" method="post" onsubmit="return confirm('Delete all banners?');">
								<input type="hidden" name="operation" value="deleteBanner">
								<input type="hidden" name="bannerName" value="ALL">
								<button type="submit" class="btn btn-danger btn-sm">Delete All</button>
							</form>
						</div>
						<%
						}
						%>
						<table class="table table-hover mb-0">
							<tr class="table-primary">
								<th>Preview</th>
								<th>File Name</th>
								<th class="text-center">Action</th>
							</tr>
							<%
							for (File f : bannerFiles) {
							%>
							<tr>
								<td style="max-width: 240px;"><img src="Images/banners/<%=f.getName()%>" class="img-fluid rounded"></td>
								<td class="align-middle"><%=f.getName()%></td>
								<td class="text-center align-middle">
									<form action="AddOperationServlet" method="post" onsubmit="return confirm('Delete this banner?');">
										<input type="hidden" name="operation" value="deleteBanner">
										<input type="hidden" name="bannerName" value="<%=f.getName()%>">
										<button type="submit" class="btn btn-danger">Delete</button>
									</form>
								</td>
							</tr>
							<%
							}
							%>
						</table>
						<%
						} else {
						%>
						<div class="text-center py-3">
							<p class="mb-1">No banners uploaded yet.</p>
							<p class="text-secondary mb-0">Upload at least one to show in the homepage carousel.</p>
						</div>
						<%
						}
						%>
					</div>
				</div>
			</div>
		</div>
	</div>
</body>
</html>
