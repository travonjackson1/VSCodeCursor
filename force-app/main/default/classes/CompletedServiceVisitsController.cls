public with sharing class CompletedServiceVisitsController {
    
    @AuraEnabled(cacheable=true)
    public static List<Route_Service_Log__c> getCompletedVisits(Id contactId) {
        if (contactId == null) {
            return new List<Route_Service_Log__c>();
        }
        
        try {
            return [
                SELECT Id, Name, Visit_Date__c, Status__c, Technician_Notes__c
                FROM Route_Service_Log__c
                WHERE Customer_Contact__c = :contactId
                AND Status__c = 'Completed'
                ORDER BY Visit_Date__c DESC
                LIMIT 50
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving service visits: ' + e.getMessage());
        }
    }
}