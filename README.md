# StageVerse: Live Event Ticketing & Smart Seat Allocation Console

A Salesforce Lightning Application built for live event ticketing, real-time seat allocation, concurrency-safe bookings, automated email confirmations, and executive analytics dashboards.

## Key Features
- **Data Model:** Custom objects (`Venue__c`, `Event__c`, `Seat__c`, `Ticket_Booking__c`, `Booking_Seat__c`) with role-based access for Event Managers and Box Office Executives.
- **Concurrency Protection:** Apex `SeatBookingController` using `FOR UPDATE` row-level locking and `Database.rollback(sp)` to prevent double-booking.
- **Automated Emails:** `BookingEmailService` sends instant booking confirmations and event-day reminders.
- **Analytics Dashboard:** `StageVerse Executive Console` tracking Revenue by Event, Seat Occupancy, and Bookings by Category with interactive `Event: Event Name` filtering.
- **Testing:** `SeatBookingControllerTest` passes **4/4** unit tests (`0` failures).

## Repository Structure
- `classes/` — Apex controllers, email service, and unit tests
- `StageVerse Lightning App/` — Application verification screenshot
- `Apex Test Classes/` — Test execution verification screenshot
- Project documentation PDF/Markdown
