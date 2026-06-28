/**
 * @description Service class handling SA ID decoding and data persistence.
 */
public with sharing class SAIDService {

    /**
     * @description Decodes a 13-digit South African ID number into its components.
     * @param       idNumber - validated 13-digit SA ID string
     * @return      Map containing dateOfBirth, birthYear, gender, saCitizen
     */
    public static Map<String, Object> decodeIDNumber(String idNumber) {
        if (String.isBlank(idNumber) || idNumber.length() != 13) {
            throw new SAIDException('Invalid ID number length.');
        }

        Map<String, Object> decoded = new Map<String, Object>();

        Integer yr       = Integer.valueOf(idNumber.substring(0, 2));
        Integer mo       = Integer.valueOf(idNumber.substring(2, 4));
        Integer dy       = Integer.valueOf(idNumber.substring(4, 6));
        Integer fullYear = (yr <= 25) ? (2000 + yr) : (1900 + yr);

        decoded.put('dateOfBirth', Date.newInstance(fullYear, mo, dy));
        decoded.put('birthYear',   String.valueOf(fullYear));

        Integer genderDigits = Integer.valueOf(idNumber.substring(6, 10));
        decoded.put('gender', genderDigits >= 5000 ? 'Male' : 'Female');
        decoded.put('saCitizen', idNumber.substring(10, 11) == '0');

        return decoded;
    }

    /**
     * @description Upserts SA_ID_Search__c record, increments Search_Count__c.
     * @param       idNumber - the SA ID string
     * @param       decoded  - decoded map from decodeIDNumber()
     * @return      The upserted SA_ID_Search__c record
     */
public static SA_ID_Search__c upsertIDRecord(String idNumber, Map<String, Object> decoded) {
    List<SA_ID_Search__c> existing = [
        SELECT Id, Search_Count__c
        FROM SA_ID_Search__c
        WHERE ID_Number__c = :idNumber
        LIMIT 1
    ];

    SA_ID_Search__c record;

    if (existing.isEmpty()) {
        record = new SA_ID_Search__c(
            ID_Number__c     = idNumber,
            Date_of_Birth__c = (Date)decoded.get('dateOfBirth'),
            Gender__c        = (String)decoded.get('gender'),
            SA_Citizen__c    = (Boolean)decoded.get('saCitizen'),
            Search_Count__c  = 1
        );
        insert record;
    } else {
        record = existing[0];
        record.Search_Count__c = record.Search_Count__c + 1;
        record.Date_of_Birth__c = (Date)decoded.get('dateOfBirth');
        record.Gender__c = (String)decoded.get('gender');
        record.SA_Citizen__c = (Boolean)decoded.get('saCitizen');
        update record;
    }

    return [SELECT Id, ID_Number__c, Search_Count__c, Date_of_Birth__c, Gender__c, SA_Citizen__c 
            FROM SA_ID_Search__c WHERE Id = :record.Id LIMIT 1];
}

    public class SAIDException extends Exception {}
}