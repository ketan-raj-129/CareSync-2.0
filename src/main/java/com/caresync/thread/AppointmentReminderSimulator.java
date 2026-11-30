package com.caresync.thread;

import com.caresync.dao.AppointmentDAO;
import com.caresync.model.Appointment;

import java.util.List;

/**
 * Background thread for appointment reminder simulation.
 * Demonstrates Java Multithreading and Concurrency.
 */
public class AppointmentReminderSimulator extends Thread {

    private volatile boolean running = true;
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private static final long SLEEP_INTERVAL_MS = 45000; // Run every 45 seconds

    public AppointmentReminderSimulator() {
        super("CareSync-ReminderThread");
        setDaemon(true); // Don't prevent JVM shutdown
    }

    @Override
    public void run() {
        System.out.println("[AppointmentReminderSimulator] Background reminder thread started.");

        while (running) {
            try {
                // Find upcoming confirmed appointments within 24 hours
                List<Appointment> upcoming = appointmentDAO.getUpcomingWithinHours(24);

                if (!upcoming.isEmpty()) {
                    System.out.println("=================================================");
                    System.out.println("[SIMULATED REMINDER DISPATCHER] (" + upcoming.size() + " upcoming visits found)");
                    for (Appointment appt : upcoming) {
                        System.out.printf(" >> [ALERT DISPATCHED] To: %s (Phone: %s) | Reminder: Upcoming appointment with Dr. %s on %s at %s for '%s'%n",
                                appt.getPatientName(),
                                appt.getPatientPhone() != null ? appt.getPatientPhone() : "N/A",
                                appt.getDoctorName(),
                                appt.getAppointmentDate(),
                                appt.getStartTime(),
                                appt.getReason()
                        );
                    }
                    System.out.println("=================================================");
                } else {
                    // System.out.println("[AppointmentReminderSimulator] No upcoming appointments in next 24h.");
                }

                Thread.sleep(SLEEP_INTERVAL_MS);
            } catch (InterruptedException e) {
                System.out.println("[AppointmentReminderSimulator] Reminder thread interrupted, terminating.");
                break;
            } catch (Exception e) {
                System.err.println("[AppointmentReminderSimulator] Error checking reminders: " + e.getMessage());
                try {
                    Thread.sleep(10000);
                } catch (InterruptedException ignored) {}
            }
        }
        System.out.println("[AppointmentReminderSimulator] Reminder thread stopped.");
    }

    public void stopSimulation() {
        this.running = false;
        this.interrupt();
    }
}
