package com.eazydeals.servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import javax.imageio.ImageIO;
import com.eazydeals.dao.CategoryDao;
import com.eazydeals.dao.ProductDao;
import com.eazydeals.entities.Category;
import com.eazydeals.entities.Message;
import com.eazydeals.entities.Product;
import com.eazydeals.helper.ConnectionProvider;

@MultipartConfig
public class AddOperationServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		String operation = request.getParameter("operation");
		CategoryDao catDao = new CategoryDao(ConnectionProvider.getConnection());
		ProductDao pdao = new ProductDao(ConnectionProvider.getConnection());
		HttpSession session = request.getSession();
		Message message = null;

		if (operation.trim().equals("addCategory")) {

			String categoryName = request.getParameter("category_name");
			Part part = request.getPart("category_img");
			Category category = new Category(categoryName, part.getSubmittedFileName());
			boolean flag = catDao.saveCategory(category);

			String uploadDir = request.getServletContext().getRealPath("/") + "Product_imgs";
			new File(uploadDir).mkdirs();
			String path = uploadDir + File.separator + part.getSubmittedFileName();

			try {
				FileOutputStream fos = new FileOutputStream(path);
				InputStream is = part.getInputStream();
				byte[] data = new byte[is.available()];
				is.read(data);
				fos.write(data);
				fos.flush();
				fos.close();

			} catch (Exception e) {
				e.printStackTrace();
			}

			if (flag) {
				message = new Message("Category added successfully!!", "success", "alert-success");
			} else {
				message = new Message("Something went wrong! Try again!!", "error", "alert-danger");
			}
			session.setAttribute("message", message);
			response.sendRedirect("admin.jsp");

		} else if (operation.trim().equals("addProduct")) {

			// add product to database
			String pName = request.getParameter("name");
			String pDesc = request.getParameter("description");
			int pPrice = Integer.parseInt(request.getParameter("price"));
			int pDiscount = Integer.parseInt(request.getParameter("discount"));
			if (pDiscount < 0 || pDiscount > 100) {
				pDiscount = 0;
			}
			int pQuantity = Integer.parseInt(request.getParameter("quantity"));
			Part part = request.getPart("photo");
			int categoryType = Integer.parseInt(request.getParameter("categoryType"));

			Product product = new Product(pName, pDesc, pPrice, pDiscount, pQuantity, part.getSubmittedFileName(),
					categoryType);
			boolean flag = pdao.saveProduct(product);

			String uploadDir = request.getServletContext().getRealPath("/") + "Product_imgs";
			new File(uploadDir).mkdirs();
			String path = uploadDir + File.separator + part.getSubmittedFileName();
			try {
				FileOutputStream fos = new FileOutputStream(path);
				InputStream is = part.getInputStream();
				byte[] data = new byte[is.available()];
				is.read(data);
				fos.write(data);
				fos.flush();
				fos.close();

			} catch (Exception e) {
				e.printStackTrace();
			}
			if (flag) {
				message = new Message("Product added successfully!!", "success", "alert-success");
			} else {
				message = new Message("Something went wrong! Try again!!", "error", "alert-danger");
			}
			session.setAttribute("message", message);
			response.sendRedirect("admin.jsp");
			
		} else if (operation.trim().equals("updateCategory")) {

			int cid = Integer.parseInt(request.getParameter("cid"));
			String name = request.getParameter("category_name");
			Part part = request.getPart("category_img");
			if (part.getSubmittedFileName().isEmpty()) {
				String image = request.getParameter("image");
				Category category = new Category(cid, name, image);
				catDao.updateCategory(category);
			} else {
				Category category = new Category(cid, name, part.getSubmittedFileName());
				catDao.updateCategory(category);
				String uploadDir = request.getServletContext().getRealPath("/") + "Product_imgs";
				new File(uploadDir).mkdirs();
				String path = uploadDir + File.separator + part.getSubmittedFileName();
				try {
					FileOutputStream fos = new FileOutputStream(path);
					InputStream is = part.getInputStream();
					byte[] data = new byte[is.available()];
					is.read(data);
					fos.write(data);
					fos.flush();
					fos.close();

				} catch (Exception e) {
					e.printStackTrace();
				}
			}
			message = new Message("Category updated successfully!!", "success", "alert-success");
			session.setAttribute("message", message);
			response.sendRedirect("display_category.jsp");
			
		} else if (operation.trim().equals("deleteCategory")) {

			int cid = Integer.parseInt(request.getParameter("cid"));
			catDao.deleteCategory(cid);
			response.sendRedirect("display_category.jsp");

		} else if (operation.trim().equals("updateProduct")) {

			int pid = Integer.parseInt(request.getParameter("pid"));
			String name = request.getParameter("name");
			float price = Float.parseFloat(request.getParameter("price"));
			String description = request.getParameter("description");
			int quantity = Integer.parseInt(request.getParameter("quantity"));
			int discount = Integer.parseInt(request.getParameter("discount"));
			if (discount < 0 || discount > 100) {
				discount = 0;
			}
			Part part = request.getPart("product_img");
			int cid = Integer.parseInt(request.getParameter("categoryType"));
			if (cid == 0) {
				cid = Integer.parseInt(request.getParameter("category"));
			}
			if (part.getSubmittedFileName().isEmpty()) {
				String image = request.getParameter("image");
				Product product = new Product(pid, name, description, price, discount, quantity, image, cid);
				pdao.updateProduct(product);
			} else {

				Product product = new Product(pid, name, description, price, discount, quantity,
						part.getSubmittedFileName(), cid);
				pdao.updateProduct(product);
				// product image upload
				String uploadDir = request.getServletContext().getRealPath("/") + "Product_imgs";
				new File(uploadDir).mkdirs();
				String path = uploadDir + File.separator + part.getSubmittedFileName();
				try {
					FileOutputStream fos = new FileOutputStream(path);
					InputStream is = part.getInputStream();
					byte[] data = new byte[is.available()];
					is.read(data);
					fos.write(data);
					fos.flush();
					fos.close();

				} catch (Exception e) {
					e.printStackTrace();
				}
			}
			message = new Message("Product updated successfully!!", "success", "alert-success");
			session.setAttribute("message", message);
			response.sendRedirect("display_products.jsp");

		} else if (operation.trim().equals("deleteProduct")) {

			int pid = Integer.parseInt(request.getParameter("pid"));
			pdao.deleteProduct(pid);
			response.sendRedirect("display_products.jsp");

		} else if (operation.trim().equals("addBanner")) {

			Part part = request.getPart("banner_img");
			if (part == null || part.getSubmittedFileName().isEmpty()) {
				message = new Message("Please choose a banner image to upload", "error", "alert-danger");
				session.setAttribute("message", message);
				response.sendRedirect("manage_banners.jsp");
				return;
			}

			String uploadDir = request.getServletContext().getRealPath("/") + "Images" + File.separator + "banners";
			new File(uploadDir).mkdirs();
			String filename = part.getSubmittedFileName();
			String path = uploadDir + File.separator + filename;
			String format = "png";
			int dot = filename.lastIndexOf('.');
			if (dot > -1 && dot < filename.length() - 1) {
				format = filename.substring(dot + 1).toLowerCase();
			}

			try (InputStream is = part.getInputStream()) {
				BufferedImage source = ImageIO.read(is);
				if (source != null) {
					BufferedImage target = new BufferedImage(1920, 480,
							source.getType() == 0 ? BufferedImage.TYPE_INT_ARGB : source.getType());
					Graphics2D g2d = target.createGraphics();
					g2d.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BILINEAR);
					g2d.drawImage(source, 0, 0, 1920, 480, null);
					g2d.dispose();
					if (!ImageIO.write(target, format, new File(path))) {
						ImageIO.write(target, "png", new File(path));
					}
				} else {
					try (FileOutputStream fos = new FileOutputStream(path)) {
						byte[] buffer = new byte[8192];
						int len;
						while ((len = is.read(buffer)) != -1) {
							fos.write(buffer, 0, len);
						}
					}
				}
			} catch (Exception e) {
				e.printStackTrace();
			}

			message = new Message("Banner uploaded and resized to 1920x480", "success", "alert-success");
			session.setAttribute("message", message);
			response.sendRedirect("manage_banners.jsp");

		} else if (operation.trim().equals("deleteBanner")) {

			String bannerName = request.getParameter("bannerName");
			String uploadDir = request.getServletContext().getRealPath("/") + "Images" + File.separator + "banners";
			File bannerFolder = new File(uploadDir);
			int deleted = 0;

			if ("ALL".equalsIgnoreCase(bannerName)) {
				if (bannerFolder.exists()) {
					File[] files = bannerFolder.listFiles();
					if (files != null) {
						for (File f : files) {
							if (f.isFile()) {
								deleted += f.delete() ? 1 : 0;
							}
						}
					}
				}
			} else {
				File target = new File(uploadDir + File.separator + bannerName);
				if (target.exists()) {
					if (target.delete()) {
						deleted = 1;
					}
				}
			}

			if (deleted > 0) {
				message = new Message("Banner deleted", "success", "alert-success");
			} else {
				message = new Message("Banner not found", "error", "alert-danger");
			}
			session.setAttribute("message", message);
			response.sendRedirect("manage_banners.jsp");

		}
		return;
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		doPost(req, resp);
	}
}
