public with sharing class EscalationRequestController {

    public class EscalationResult {
        @AuraEnabled public Id escalationId;
        @AuraEnabled public String escalationName;
        @AuraEnabled public Boolean isCritical = false;
        @AuraEnabled public Boolean taskCreated = false;
        @AuraEnabled public String managerName;
        @AuraEnabled public String message;
    }

    @AuraEnabled
    public static EscalationResult submitEscalation(
        String contactId,
        String issueSummary,
        String issueDescription,
        String urgencyLevel
    ) {
        try {
            EscalationResult res = new EscalationResult();
            Boolean critical = (urgencyLevel == 'Critical');
            res.isCritical = critical;

            Escalation_Request__c esc = new Escalation_Request__c();
            esc.Contact__c = String.isBlank(contactId) ? null : (Id) contactId;
            esc.Issue_Summary__c = issueSummary;
            esc.Issue_Description__c = issueDescription;
            esc.Urgency_Level__c = urgencyLevel;
            esc.Status__c = 'Submitted';
            esc.Is_Critical__c = critical;
            insert esc;

            esc = [
                SELECT Id, Name
                FROM Escalation_Request__c
                WHERE Id = :esc.Id
                LIMIT 1
            ];
            res.escalationId = esc.Id;
            res.escalationName = esc.Name;

            if (critical) {
                User submitter = [
                    SELECT Id, Name, ManagerId, Manager.Name
                    FROM User
                    WHERE Id = :UserInfo.getUserId()
                    LIMIT 1
                ];

                if (submitter.ManagerId != null) {
                    Task reviewTask = new Task();
                    reviewTask.OwnerId = submitter.ManagerId;
                    reviewTask.WhatId = esc.Id;
                    if (String.isNotBlank(contactId)) {
                        reviewTask.WhoId = (Id) contactId;
                    }
                    reviewTask.Subject = 'Review Critical Escalation: ' + esc.Name;
                    reviewTask.Priority = 'High';
                    reviewTask.Status = 'Not Started';
                    reviewTask.ActivityDate = Date.today().addDays(1);
                    reviewTask.Description =
                        'A CRITICAL escalation was submitted by ' + submitter.Name + '.\n\n' +
                        'Issue Summary: ' + issueSummary + '\n\n' +
                        'Issue Description: ' + (String.isBlank(issueDescription) ? 'N/A' : issueDescription);
                    insert reviewTask;

                    res.taskCreated = true;
                    res.managerName = submitter.Manager.Name;
                    res.message = 'Critical escalation flagged. A review task was assigned to ' + submitter.Manager.Name + '.';
                } else {
                    res.message = 'Critical escalation flagged, but no manager is set for your user, so no review task could be created.';
                }
            } else {
                res.message = 'Escalation submitted successfully.';
            }

            return res;
        } catch (Exception e) {
            throw new AuraHandledException('Could not submit escalation: ' + e.getMessage());
        }
    }
}
