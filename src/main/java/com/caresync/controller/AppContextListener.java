package com.caresync.controller;

import com.caresync.thread.AppointmentReminderSimulator;
import com.caresync.util.DBInitializer;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/**
 * Application Lifecycle Listener.
 * Initialises Database and starts background Reminder Thread on application boot.
 */
@WebListener
public class AppContextListener implements ServletContextListener {

    private AppointmentReminderSimulator reminderSimulator;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("[AppContextListener] CareSync Web Application Initializing...");

        // 1. Initialize and verify Database & Demo Credentials
        DBInitializer.initialize();

        // 2. Start background multithreading reminder simulator
        reminderSimulator = new AppointmentReminderSimulator();
        reminderSimulator.start();

        System.out.println("[AppContextListener] CareSync Web Application Ready!");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println("[AppContextListener] CareSync Web Application Shutting Down...");
        if (reminderSimulator != null) {
            reminderSimulator.stopSimulation();
        }
    }
}
