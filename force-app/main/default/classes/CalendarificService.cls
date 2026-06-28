/**
 * @description Service class handling Calendarific API callouts.
 *              Uses Named Credential for secure API key storage.
 */
public with sharing class CalendarificService {

    private static final String NAMED_CREDENTIAL = 'callout:Calendarific_API';
    private static final String COUNTRY_CODE     = 'ZA';

    /**
     * @description Retrieves public holidays for a given year from Calendarific API.
     * @param       year - 4-digit year string extracted from SA ID number
     * @return      List of holiday maps containing name and date
     */
    public static List<Map<String, String>> getPublicHolidays(String year) {
        String apiKey = Calendarific_Setting__mdt.getInstance('Default').API_Key__c;
        List<Map<String, String>> holidays = new List<Map<String, String>>();

        HttpRequest req = new HttpRequest();
        req.setEndpoint(NAMED_CREDENTIAL + '/api/v2/holidays?api_key=' + apiKey + '&country=' + COUNTRY_CODE + '&year=' + year);
        req.setMethod('GET');
        req.setTimeout(10000);

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            Map<String, Object> body = (Map<String, Object>)JSON.deserializeUntyped(res.getBody());
            Map<String, Object> response = (Map<String, Object>)body.get('response');
            List<Object> holidayList = (List<Object>)response.get('holidays');

            for (Object h : holidayList) {
                Map<String, Object> holiday    = (Map<String, Object>)h;
                Map<String, Object> dateObj    = (Map<String, Object>)holiday.get('date');
                Map<String, Object> dtParts    = (Map<String, Object>)dateObj.get('datetime');
                
                Map<String, String> holidayMap = new Map<String, String>();
                holidayMap.put('name', (String)holiday.get('name'));
                holidayMap.put('date', 
                    dtParts.get('year') + '-' + 
                    String.valueOf(dtParts.get('month')).leftPad(2, '0') + '-' + 
                    String.valueOf(dtParts.get('day')).leftPad(2, '0')
                );
                holidayMap.put('description', (String)holiday.get('description'));
                holidays.add(holidayMap);
            }
        } else {
            throw new CalendarificException('API call failed with status: ' + res.getStatusCode());
        }

        return holidays;
    }

    public class CalendarificException extends Exception {}
}