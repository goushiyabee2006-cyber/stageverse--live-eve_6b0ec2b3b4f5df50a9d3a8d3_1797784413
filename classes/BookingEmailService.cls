public with sharing class BookingEmailService {
    public static void sendBookingConfirmation(String customerEmail, String bookingName, String customerName) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] { customerEmail });
        mail.setSubject('StageVerse Booking & Event Reminder: ' + bookingName);
        mail.setPlainTextBody(
            'Hello ' + customerName + ',\n\n' +
            'Thank you for booking with StageVerse! Your tickets are confirmed.\n' +
            'Please keep this email as your booking confirmation and event-day reminder.\n\n' +
            'Best regards,\nStageVerse Team'
        );
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}
