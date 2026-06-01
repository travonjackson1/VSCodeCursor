@isTest
private class EscalationRequestControllerTest {

    private static User buildUser(Id profileId, String alias) {
        String uniq = alias + DateTime.now().getTime();
        return new User(
            ProfileId = profileId,
            Username = uniq + '@escalationtest.example.com',
            LastName = 'Tester',
            Email = uniq + '@escalationtest.example.com',
            Alias = alias.left(8),
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
    }

    @isTest
    static void testCriticalCreatesManagerTask() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User manager;
        User submitter;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            manager = buildUser(p.Id, 'mgr');
            insert manager;
            submitter = buildUser(p.Id, 'sub');
            submitter.ManagerId = manager.Id;
            insert submitter;
        }

        Contact c = new Contact(LastName = 'Escalation Contact');
        insert c;

        Test.startTest();
        System.runAs(submitter) {
            EscalationRequestController.EscalationResult res =
                EscalationRequestController.submitEscalation(
                    c.Id, 'Critical issue', 'Details here', 'Critical');
            System.assertEquals(true, res.isCritical, 'Should be flagged critical');
            System.assertEquals(true, res.taskCreated, 'Manager task should be created');
            System.assertNotEquals(null, res.managerName, 'Manager name should be resolved');
        }
        Test.stopTest();

        Escalation_Request__c esc = [
            SELECT Is_Critical__c, Status__c FROM Escalation_Request__c LIMIT 1
        ];
        System.assertEquals(true, esc.Is_Critical__c, 'Record should be flagged');

        Task t = [SELECT OwnerId, Priority, WhatId FROM Task LIMIT 1];
        System.assertEquals(manager.Id, t.OwnerId, 'Task should be owned by manager');
        System.assertEquals('High', t.Priority, 'Task should be high priority');
    }

    @isTest
    static void testNonCriticalCreatesNoTask() {
        Contact c = new Contact(LastName = 'Normal Contact');
        insert c;

        Test.startTest();
        EscalationRequestController.EscalationResult res =
            EscalationRequestController.submitEscalation(
                c.Id, 'Minor issue', 'Low priority details', 'Low');
        Test.stopTest();

        System.assertEquals(false, res.isCritical, 'Should not be critical');
        System.assertEquals(false, res.taskCreated, 'No task should be created');
        System.assertEquals(0, [SELECT COUNT() FROM Task], 'No tasks expected');

        Escalation_Request__c esc = [SELECT Is_Critical__c FROM Escalation_Request__c LIMIT 1];
        System.assertEquals(false, esc.Is_Critical__c, 'Record should not be flagged');
    }
}
