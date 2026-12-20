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

## How Ticket Booking Works (End-to-End Flow)

StageVerse lets Box Office Executives and Event Managers book live event tickets safely in real time without double-booking.

### 1. Select an Event
- Open the **StageVerse** Lightning App and go to the **Ticketing Console** tab.
- Choose an upcoming event (e.g., *StageVerse Live Concert*) from the event dropdown.
- Behind the scenes, `SeatBookingController.getUpcomingEvents()` loads all `Scheduled` or `Live` events from `Event__c`.

### 2. View Live Seat Availability
- Once an event is selected, `SeatBookingController.getSeatsForEvent(eventId)` fetches all `Seat__c` records ordered by Row and Seat Number.
- The Seat Map displays seats color-coded by category (**VIP**, **Premium**, **Standard**) and live status:
  - **Available:** Clickable and ready to select.
  - **Booked:** Disabled (greyed out) so it cannot be selected again.

### 3. Pick Seats & Enter Customer Details
- Click one or more available seats to add them to the booking. The total price updates automatically from each seat's `Price__c`.
- Enter the customer's **Name** and **Email**.
- Click **Confirm Booking**.

### 4. Safe Atomic Booking (No Double-Booking)
When **Confirm Booking** is clicked, `SeatBookingController.bookSeats(...)` runs inside a single transaction with rollback safety:
1. **Validation:** Checks that at least one seat is selected.
2. **Row-Level Locking (`FOR UPDATE`):** Locks the selected `Seat__c` records so no two agents can book the same seat at the exact same time.
3. **Status Check:** Confirms every locked seat is still `Available`. If another agent just booked it, the transaction aborts and shows an error message.
4. **Create Booking Record:** Inserts a parent `Ticket_Booking__c` record with customer details, `Total_Amount__c`, and `Payment_Status__c = 'Confirmed'`.
5. **Link Seats:** Creates `Booking_Seat__c` junction records linking each selected seat to the booking.
6. **Update Seat Status:** Updates all booked `Seat__c` records to `Status__c = 'Booked'`.
7. **Rollback Safety:** If any step fails, `Database.rollback(sp)` reverts everything cleanly so no partial or orphan records are left behind.

### 5. Email Confirmation & Live Updates
- `BookingEmailService.sendBookingConfirmation(...)` sends a confirmation and event-day reminder email to the customer using `Messaging.SingleEmailMessage`.
- The Seat Map refreshes automatically so the newly booked seats immediately appear as **Booked**.
- The **StageVerse Executive Console** dashboard updates **Revenue by Event**, **Seat Occupancy**, and **Bookings by Category** in real time.
