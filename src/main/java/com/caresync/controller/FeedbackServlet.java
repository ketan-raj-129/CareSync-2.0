package com.caresync.controller;

import com.caresync.dao.FeedbackDAO;
import com.caresync.model.Feedback;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Public servlet handling visitor and patient feedback submissions.
 */
@WebServlet(name = "FeedbackServlet", urlPatterns = {"/feedback"})
public class FeedbackServlet extends HttpServlet {

    private FeedbackDAO feedbackDAO;

    @Override
    public void init() throws ServletException {
        this.feedbackDAO = new FeedbackDAO();
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        // Basic honeypot anti-spam check: if website_url field is filled, silently discard
        String honeypot = req.getParameter("website_url");
        if (honeypot != null && !honeypot.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/#feedback");
            return;
        }

        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String category = req.getParameter("category");
        String ratingStr = req.getParameter("rating");
        String message = req.getParameter("message");
        String consent = req.getParameter("consent");

        // Validation
        if (message == null || message.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/#feedback?error=Message+cannot+be+empty");
            return;
        }

        int rating = 5;
        if (ratingStr != null && !ratingStr.trim().isEmpty()) {
            try {
                rating = Integer.parseInt(ratingStr.trim());
                if (rating < 1) rating = 1;
                if (rating > 5) rating = 5;
            } catch (NumberFormatException ignored) {}
        }

        if (category == null || category.trim().isEmpty()) {
            category = "General Feedback";
        }

        String ipAddress = req.getRemoteAddr();

        Feedback feedback = new Feedback();
        feedback.setName(name != null && !name.trim().isEmpty() ? name.trim() : "Anonymous Patient");
        feedback.setEmail(email != null && !email.trim().isEmpty() ? email.trim() : null);
        feedback.setCategory(category.trim());
        feedback.setRating(rating);
        feedback.setMessage(message.trim());
        feedback.setIpAddress(ipAddress);
        feedback.setReviewed(false);
        // By default, feedback is not published publicly unless explicitly approved by admin
        feedback.setPublic(false);

        boolean saved = feedbackDAO.save(feedback);
        if (saved) {
            resp.sendRedirect(req.getContextPath() + "/#feedback?feedbackSuccess=true");
        } else {
            resp.sendRedirect(req.getContextPath() + "/#feedback?error=Could+not+save+feedback.+Please+try+again.");
        }
    }
}
