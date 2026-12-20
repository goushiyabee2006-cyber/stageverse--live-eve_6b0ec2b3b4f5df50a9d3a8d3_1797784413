public with sharing class SeatBookingController {

    @AuraEnabled(cacheable=true)
    public static List<Event__c> getUpcomingEvents() {
        return [
            SELECT Id, Name, Event_Date__c, Status__c, Venue__r.Name, Total_Seats__c, Booked_Seats__c, Total_Revenue__c
            FROM Event__c
            WHERE Status__c IN ('Scheduled', 'Live')
            ORDER BY Event_Date__c ASC
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Seat__c> getSeatsForEvent(Id eventId) {
        return [
            SELECT Id, Name, Row__c, Seat_Number__c, Category__c, Price__c, Status__c
            FROM Seat__c
            WHERE Event__c = :eventId
            ORDER BY Row__c ASC, Seat_Number__c ASC
        ];
    }

    @AuraEnabled
    public static Id bookSeats(Id eventId, List<Id> seatIds, String customerName, String customerEmail) {
        if (seatIds == null || seatIds.isEmpty()) {
            throw new AuraHandledException('Please select at least one seat before booking.');
        }

        Savepoint sp = Database.setSavepoint();
        try {
            // Database-level row locking using FOR UPDATE to prevent double-booking
            List<Seat__c> lockedSeats = [
                SELECT Id, Name, Price__c, Status__c
                FROM Seat__c
                WHERE Id IN :seatIds
                FOR UPDATE
            ];

            if (lockedSeats.size() != seatIds.size()) {
                throw new AuraHandledException('One or more selected seats could not be found.');
            }

            Decimal totalAmount = 0;
            for (Seat__c seat : lockedSeats) {
                if (seat.Status__c != 'Available') {
                    throw new AuraHandledException('Seat ' + seat.Name + ' is no longer available. Please refresh the seat map.');
                }
                seat.Status__c = 'Booked';
                totalAmount += (seat.Price__c != null ? seat.Price__c : 0);
            }

            // 1. Insert parent Ticket_Booking__c record
            Ticket_Booking__c newBooking = new Ticket_Booking__c(
                Event__c = eventId,
                Customer_Name__c = customerName,
                Customer_Email__c = customerEmail,
                Total_Amount__c = totalAmount,
                Payment_Status__c = 'Confirmed'
            );
            insert newBooking;

            // 2. Insert Booking_Seat__c junction records
            List<Booking_Seat__c> bookingSeats = new List<Booking_Seat__c>();
            for (Seat__c seat : lockedSeats) {
                bookingSeats.add(new Booking_Seat__c(
                    Booking__c = newBooking.Id,
                    Seat__c = seat.Id
                ));
            }
            insert bookingSeats;

            // 3. Commit seat status updates
            update lockedSeats;

            return newBooking.Id;

        } catch (Exception e) {
            Database.rollback(sp);
            throw new AuraHandledException(e.getMessage());
        }
    }
}
