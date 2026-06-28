/**
 * @description Test class for SAIDSearchController covering both AuraEnabled methods.
 */
@isTest
private class SAIDSearchControllerTest {

    private class CalendarificMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{"response":{"holidays":[{"name":"New Year\'s Day","description":"Public holiday","date":{"datetime":{"year":1980,"month":1,"day":1}}}]}}');
            return res;
        }
    }

    @isTest
    static void testSaveIDRecord_Success() {
        String idNumber = '8001015009087';

        Test.startTest();
        Map<String, Object> result = SAIDSearchController.saveIDRecord(idNumber);
        Test.stopTest();

        System.assertEquals(true, result.get('success'), 'Should succeed');
        System.assertNotEquals(null, result.get('decoded'), 'Decoded info should be present');
        System.assertEquals(1, result.get('searchCount'), 'Search count should be 1');
    }

    @isTest
    static void testSaveIDRecord_InvalidID() {
        Test.startTest();
        Map<String, Object> result = SAIDSearchController.saveIDRecord('123');
        Test.stopTest();

        System.assertEquals(false, result.get('success'), 'Should fail for invalid ID');
        System.assertNotEquals(null, result.get('error'), 'Error message should be present');
    }

    @isTest
    static void testFetchHolidays_Success() {
        Test.setMock(HttpCalloutMock.class, new CalendarificMock());

        Test.startTest();
        Map<String, Object> result = SAIDSearchController.fetchHolidays('1980');
        Test.stopTest();

        System.assertEquals(true, result.get('success'), 'Should succeed');
        System.assertNotEquals(null, result.get('holidays'), 'Holidays should be present');
    }

    @isTest
    static void testFetchHolidays_Failure() {
        Test.startTest();
        Map<String, Object> result = SAIDSearchController.fetchHolidays('1980');
        Test.stopTest();

        // Without mock, callout fails gracefully
        System.assertNotEquals(null, result, 'Result should not be null');
    }

    @isTest
    static void testSaveIDRecord_SearchCountIncrements() {
        String idNumber = '8001015009087';

        // First search
        SAIDSearchController.saveIDRecord(idNumber);

        Test.startTest();
        Map<String, Object> result = SAIDSearchController.saveIDRecord(idNumber);
        Test.stopTest();

        System.assertEquals(true, result.get('success'), 'Should succeed');
        System.assertEquals(2, result.get('searchCount'), 'Count should be 2');
    }
}