@isTest
private class SeatBookingControllerTest {

    @testSetup
    static void setupTestData() {
        Venue__c venue = new Venue__c(Name = 'Grand Arena', Location__c = 'Bengaluru', Total_Capacity__c = 200);
        insert venue;

        Event__c evt = new Event__c(
            Name = 'StageVerse Live Concert',
            Venue__c = venue.Id,
            Event_Date__c = System.now().addDays(5),
            Status__c = 'Scheduled'
        );
        insert evt;

        List<Seat__c> seats = new List<Seat__c>{
            new Seat__c(Name = 'A-1', Event__c = evt.Id, Row__c = 'A', Seat_Number__c = 1, Category__c = 'VIP', Price__c = 2500, Status__c = 'Available'),
            new Seat__c(Name = 'A-2', Event__c = evt.Id, Row__c = 'A', Seat_Number__c = 2, Category__c = 'VIP', Price__c = 2500, Status__c = 'Available')
        };
        insert seats;
    }

    @isTest
    static void testGetEventsAndSeats() {
        List<Event__c> events = SeatBookingController.getUpcomingEvents();
        System.assertEquals(1, events.size(), 'Should return 1 scheduled event');

        List<Seat__c> seats = SeatBookingController.getSeatsForEvent(events[0].Id);
        System.assertEquals(2, seats.size(), 'Should return 2 seats for the event');
    }

    @isTest
    static void testSuccessfulSeatBooking() {
        Event__c evt = [SELECT Id FROM Event__c LIMIT 1];
        List<Seat__c> seats = SeatBookingController.getSeatsForEvent(evt.Id);
        List<Id> seatIds = new List<Id>{ seats[0].Id, seats[1].Id };

        Test.startTest();
        Id bookingId = SeatBookingController.bookSeats(evt.Id, seatIds, 'Goushiya Bee', 'goushiya@stageverse.com');
        Test.stopTest();

        System.assertNotEquals(null, bookingId, 'Booking record ID must not be null');
        List<Seat__c> updatedSeats = [SELECT Status__c FROM Seat__c WHERE Id IN :seatIds];
        for (Seat__c s : updatedSeats) {
            System.assertEquals('Booked', s.Status__c, 'Seat status must update to Booked');
        }
    }

    @isTest
    static void testDoubleBookingPrevention() {
        Event__c evt = [SELECT Id FROM Event__c LIMIT 1];
        Seat__c seat = [SELECT Id FROM Seat__c LIMIT 1];
        SeatBookingController.bookSeats(evt.Id, new List<Id>{ seat.Id }, 'User One', 'one@stageverse.com');

        Boolean exceptionCaught = false;
        Test.startTest();
        try {
            SeatBookingController.bookSeats(evt.Id, new List<Id>{ seat.Id }, 'User Two', 'two@stageverse.com');
        } catch (AuraHandledException e) {
            exceptionCaught = true;
        }
        Test.stopTest();

        System.assertEquals(true, exceptionCaught, 'Booking an already booked seat must throw an AuraHandledException');
    }

    @isTest
    static void testEmptySeatSelection() {
        Event__c evt = [SELECT Id FROM Event__c LIMIT 1];
        Boolean exceptionCaught = false;
        Test.startTest();
        try {
            SeatBookingController.bookSeats(evt.Id, new List<Id>(), 'User Three', 'three@stageverse.com');
        } catch (AuraHandledException e) {
            exceptionCaught = true;
        }
        Test.stopTest();

        System.assertEquals(true, exceptionCaught, 'Empty seat list must throw an AuraHandledException');
    }
}
