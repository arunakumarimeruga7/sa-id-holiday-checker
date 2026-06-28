/**
 * @description Test class for CalendarificService using HTTP callout mock.
 */
@isTest
private class CalendarificServiceTest {

    /**
     * @description Mock HTTP response for Calendarific API
     */
    private class CalendarificMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{"response":{"holidays":[{"name":"New Year\'s Day","description":"Public holiday","date":{"datetime":{"year":1980,"month":1,"day":1}}}]}}');
            return res;
        }
    }

    /**
     * @description Mock for failed API response
     */
    private class CalendarificFailMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(404);
            res.setBody('Not Found');
            return res;
        }
    }

    @isTest
    static void testGetPublicHolidays_Success() {
        Test.setMock(HttpCalloutMock.class, new CalendarificMock());

        Test.startTest();
        List<Map<String, String>> holidays = CalendarificService.getPublicHolidays('1980');
        Test.stopTest();

        System.assertNotEquals(null, holidays, 'Holidays should not be null');
        System.assertEquals(1, holidays.size(), 'Should return 1 holiday');
        System.assertEquals('New Year\'s Day', holidays[0].get('name'), 'Holiday name should match');
    }

    @isTest
    static void testGetPublicHolidays_Failure() {
        Test.setMock(HttpCalloutMock.class, new CalendarificFailMock());

        Test.startTest();
        try {
            CalendarificService.getPublicHolidays('1980');
            System.assert(false, 'Should have thrown exception');
        } catch (CalendarificService.CalendarificException e) {
            System.assert(e.getMessage().contains('404'), 'Should throw 404 exception');
        }
        Test.stopTest();
    }
}