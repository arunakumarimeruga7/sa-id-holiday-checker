/**
 * @description Test class for SAIDService covering decode and upsert logic.
 */
@isTest
private class SAIDServiceTest {

    @isTest
    static void testDecodeIDNumber_Male_Citizen() {
        String idNumber = '8001015009087';
        Map<String, Object> result = SAIDService.decodeIDNumber(idNumber);

        System.assertEquals(Date.newInstance(1980, 1, 1), result.get('dateOfBirth'), 'DOB should be 1980-01-01');
        System.assertEquals('Male', result.get('gender'), 'Gender should be Male');
        System.assertEquals(true, result.get('saCitizen'), 'Should be SA Citizen');
        System.assertEquals('1980', result.get('birthYear'), 'Birth year should be 1980');
    }

    @isTest
    static void testDecodeIDNumber_Female_NonCitizen() {
        // Digits 6-9 below 5000 = Female, digit 10 = 0 = SA Citizen
        String idNumber = '9001044800086';
        Map<String, Object> result = SAIDService.decodeIDNumber(idNumber);
    
        System.assertEquals('Female', result.get('gender'), 'Gender should be Female');
        System.assertEquals(Date.newInstance(1990, 1, 4), result.get('dateOfBirth'), 'DOB should be 1990-01-04');
        System.assertEquals(true, result.get('saCitizen'), 'Should be SA Citizen');
        System.assertEquals('1990', result.get('birthYear'), 'Birth year should be 1990');
    }

    @isTest
    static void testDecodeIDNumber_Invalid() {
        try {
            SAIDService.decodeIDNumber('123');
            System.assert(false, 'Should have thrown exception');
        } catch (SAIDService.SAIDException e) {
            System.assert(e.getMessage().contains('Invalid'), 'Should throw invalid exception');
        }
    }

    @isTest
    static void testUpsertIDRecord_NewRecord() {
        String idNumber = '8001015009087';
        Map<String, Object> decoded = SAIDService.decodeIDNumber(idNumber);

        Test.startTest();
        SA_ID_Search__c record = SAIDService.upsertIDRecord(idNumber, decoded);
        Test.stopTest();

        System.assertNotEquals(null, record.Id, 'Record should have been created');
        System.assertEquals(1, record.Search_Count__c, 'Search count should be 1');
        System.assertEquals(idNumber, record.ID_Number__c, 'ID number should match');
    }

    @isTest
    static void testUpsertIDRecord_ExistingRecord_IncrementsCount() {
        String idNumber = '8001015009087';
        Map<String, Object> decoded = SAIDService.decodeIDNumber(idNumber);

        // First search
        SAIDService.upsertIDRecord(idNumber, decoded);

        Test.startTest();
        // Second search — should increment
        SA_ID_Search__c record = SAIDService.upsertIDRecord(idNumber, decoded);
        Test.stopTest();

        System.assertEquals(2, record.Search_Count__c, 'Search count should be 2 after second search');
    }
}