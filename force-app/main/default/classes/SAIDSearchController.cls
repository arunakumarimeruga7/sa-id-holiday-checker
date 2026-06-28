/**
 * @description AuraEnabled controller exposing SA ID search functionality to LWC.
 *              Split into two methods to satisfy US4 order (DML first, callout second)
 *              while staying synchronous - each method is its own transaction.
 */
public with sharing class SAIDSearchController {

    /**
     * @description Call #1 from LWC. Decodes the SA ID and upserts the record.
     *              Returns decoded info + birth year so LWC can fire call #2.
     * @param       idNumber - 13-digit SA ID number string
     * @return      Map with decoded info, searchCount, and success flag
     */
    @AuraEnabled
    public static Map<String, Object> saveIDRecord(String idNumber) {
        Map<String, Object> result = new Map<String, Object>();

        try {
            Map<String, Object> decoded = SAIDService.decodeIDNumber(idNumber);
            SA_ID_Search__c record = SAIDService.upsertIDRecord(idNumber, decoded);

            result.put('success',     true);
            result.put('decoded',     decoded);
            result.put('searchCount', record.Search_Count__c);

        } catch (Exception e) {
            result.put('success', false);
            result.put('error',   e.getMessage());
        }

        return result;
    }

    /**
     * @description Call #2 from LWC. Fetches public holidays from Calendarific API.
     *              No DML in this transaction so callout is allowed.
     * @param       year - 4-digit year string
     * @return      Map with holidays list and success flag
     */
    @AuraEnabled
    public static Map<String, Object> fetchHolidays(String year) {
        Map<String, Object> result = new Map<String, Object>();

        try {
            List<Map<String, String>> holidays = CalendarificService.getPublicHolidays(year);

            result.put('success',  true);
            result.put('holidays', holidays);

        } catch (Exception e) {
            result.put('success', false);
            result.put('error',   e.getMessage());
        }

        return result;
    }
}