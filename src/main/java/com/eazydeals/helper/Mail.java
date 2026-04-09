package com.eazydeals.helper;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;
import java.io.File;
import java.io.FileWriter;
import java.io.PrintWriter;
import java.util.Date;
import java.util.Properties;

public class Mail {
	private static String env(String key, String defaultValue) {
		String value = System.getenv(key);
		if (value == null) {
			return defaultValue;
		}
		value = value.trim();
		return value.isEmpty() ? defaultValue : value;
	}

	private static String normalizeBoolean(String value, boolean defaultValue) {
		if (value == null) {
			return String.valueOf(defaultValue);
		}
		String normalized = value.trim();
		if ("true".equalsIgnoreCase(normalized)) {
			return "true";
		}
		if ("false".equalsIgnoreCase(normalized)) {
			return "false";
		}
		return String.valueOf(defaultValue);
	}

	private static String envLogPath() {
		String customPath = env("EAZYDEALS_EMAIL_LOG_PATH", "");
		if (!customPath.isBlank()) {
			return customPath;
		}
		return "email_error.log";
	}
	
	public static void sendMail(String recipientMailId, String subject, String body) {
		Properties properties = new Properties();

		String smtpHost = env("EAZYDEALS_SMTP_HOST", "smtp.gmail.com");
		String smtpPort = env("EAZYDEALS_SMTP_PORT", "587");
		String emailId = env("EAZYDEALS_SMTP_USER", "");
		String password = env("EAZYDEALS_SMTP_PASS", "");
		String fromAddress = env("EAZYDEALS_SMTP_FROM", emailId);
		String startTls = normalizeBoolean(env("EAZYDEALS_SMTP_STARTTLS", "true"), true);
		String sslEnabled = normalizeBoolean(env("EAZYDEALS_SMTP_SSL", "false"), false);
		String debug = normalizeBoolean(env("EAZYDEALS_SMTP_DEBUG", "false"), false);
		String timeoutMs = env("EAZYDEALS_SMTP_TIMEOUT_MS", "10000");
		String logPath = envLogPath();

		System.out.println("[SMTP Config] host=" + smtpHost + " port=" + smtpPort + " user=" + emailId + " pass_len=" + password.length() + " starttls=" + startTls + " ssl=" + sslEnabled + " debug=" + debug);

		if (emailId.isBlank() || password.isBlank()) {
			System.err.println("Email not configured (missing SMTP credentials). Skipping email send.");
			System.err.println("Set these environment variables and restart Tomcat:");
			System.err.println("  - EAZYDEALS_SMTP_USER  (your SMTP username / email)");
			System.err.println("  - EAZYDEALS_SMTP_PASS  (SMTP password; for Gmail use an App Password)");
			System.err.println("Optional:");
			System.err.println("  - EAZYDEALS_SMTP_FROM, EAZYDEALS_SMTP_HOST, EAZYDEALS_SMTP_PORT, EAZYDEALS_SMTP_STARTTLS, EAZYDEALS_SMTP_SSL");
			System.err.println("Windows PowerShell quick test (current terminal only):");
			System.err.println("  $env:EAZYDEALS_SMTP_USER='your@gmail.com' ; $env:EAZYDEALS_SMTP_PASS='app_password_here'");
			System.err.println("Permanent (no admin): use setx without /M, then reopen terminal and restart Tomcat.");
			throw new IllegalStateException("SMTP credentials missing (EAZYDEALS_SMTP_USER/EAZYDEALS_SMTP_PASS)");
		}

		properties.put("mail.smtp.host", smtpHost);
		properties.put("mail.transport.protocol", "smtp");
		properties.put("mail.smtp.auth", "true");
		properties.put("mail.smtp.port", smtpPort);
		properties.put("mail.smtp.ssl.trust", smtpHost);
		properties.put("mail.debug", debug);
		properties.put("mail.smtp.connectiontimeout", timeoutMs);
		properties.put("mail.smtp.timeout", timeoutMs);
		properties.put("mail.smtp.writetimeout", timeoutMs);

		boolean useSsl = "true".equalsIgnoreCase(sslEnabled);
		if (useSsl) {
			properties.put("mail.smtp.ssl.enable", "true");
			properties.put("mail.smtp.starttls.enable", "false");
		} else {
			properties.put("mail.smtp.ssl.enable", "false");
			properties.put("mail.smtp.starttls.enable", startTls);
		}

		Session session = Session.getInstance(properties, new Authenticator() {
			@Override
			protected PasswordAuthentication getPasswordAuthentication() {
				return new PasswordAuthentication(emailId, password);
			}
		});
		if ("true".equalsIgnoreCase(debug)) {
			session.setDebug(true);
			System.out.println("SMTP debug enabled (EAZYDEALS_SMTP_DEBUG=true)");
		}
		
		try {
			Message message = new MimeMessage(session);
			message.setFrom(new InternetAddress(fromAddress));
			message.setRecipient(Message.RecipientType.TO, new InternetAddress(recipientMailId));
			message.setSubject(subject);
			message.setSentDate(new Date());
			message.setContent(body, "text/html");
			Transport.send(message);
			String messageId = null;
			try {
				String[] ids = message.getHeader("Message-ID");
				if (ids != null && ids.length > 0) {
					messageId = ids[0];
				}
			} catch (Exception ignore) {
			}
			System.out.println(
					"Email sent | to=" + recipientMailId + " | from=" + fromAddress + " | host=" + smtpHost + ":" + smtpPort
							+ (messageId != null ? " | message-id=" + messageId : "") + " | subject=" + subject);
		} catch (Exception e) {
			String errMsg = "Email send failed to: " + recipientMailId + " | subject: " + subject + " | error: " + e.getClass().getSimpleName() + ": " + e.getMessage();
			System.err.println(errMsg);
			if (errMsg.contains("535-5.7.8") || errMsg.contains("BadCredentials")) {
				System.err.println("SMTP authentication failed. If using Gmail, enable 2-Step Verification and use an App Password in EAZYDEALS_SMTP_PASS.");
			}
			e.printStackTrace();
			
			try {
				File logFile = new File(logPath);
				try (FileWriter fw = new FileWriter(logFile, true); PrintWriter pw = new PrintWriter(fw)) {
					pw.println("\n=== " + new Date() + " ===");
					pw.println(errMsg);
					e.printStackTrace(pw);
				}
			} catch (Exception logErr) {
				logErr.printStackTrace();
			}
			
			throw new RuntimeException("Email send failed", e);
		}
	}
}
