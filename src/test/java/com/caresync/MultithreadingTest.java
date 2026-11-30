package com.caresync;

import com.caresync.thread.AppointmentReminderSimulator;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class MultithreadingTest {

    @Test
    public void testReminderSimulatorThreadLifecycle() throws Exception {
        AppointmentReminderSimulator simulator = new AppointmentReminderSimulator();
        assertTrue(simulator.isDaemon());
        assertEquals("CareSync-ReminderThread", simulator.getName());

        simulator.start();
        assertTrue(simulator.isAlive());

        // Let it run for a brief moment
        Thread.sleep(500);

        simulator.stopSimulation();
        simulator.join(2000);
        assertFalse(simulator.isAlive());
    }
}
