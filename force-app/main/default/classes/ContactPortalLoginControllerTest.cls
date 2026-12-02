/**
 * @description Unit tests for ContactPortalLoginController covering list view redirection
 *              and Contact retrieval in user mode.
 */
@IsTest
private class ContactPortalLoginControllerTest {
    @TestSetup
    static void setupTestData() {
        Account testAccount = new Account(Name = 'HRMS Portal Account');
        insert testAccount;

        Contact testContact = new Contact(
            FirstName = 'Siddharth',
            LastName = 'Nagargoje',
            Email = 'siddharth.nagargoje@example.com',
            Phone = '9876543210',
            Title = 'Portal User',
            AccountId = testAccount.Id
        );
        insert testContact;
    }

    @IsTest
    static void testOpenPortalWithoutSelection() {
        List<Contact> emptySelection = new List<Contact>();
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(emptySelection);
        ContactPortalLoginController controller = new ContactPortalLoginController(ssc);

        Test.startTest();
        PageReference redirectPage = controller.openPortal();
        Test.stopTest();

        Assert.isNotNull(redirectPage, 'Redirect PageReference should not be null');
        Assert.isTrue(redirectPage.getRedirect(), 'Redirect should be set to true');
        Assert.areEqual('/lightning/n/Portal_Login', redirectPage.getUrl(), 'Should redirect to Portal_Login tab');
    }

    @IsTest
    static void testOpenPortalWithSelectedContact() {
        Contact siddharth = [SELECT Id FROM Contact WHERE LastName = 'Nagargoje' LIMIT 1];
        ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(new List<Contact>{ siddharth });
        ssc.setSelected(new List<Contact>{ siddharth });
        ContactPortalLoginController controller = new ContactPortalLoginController(ssc);

        Test.startTest();
        PageReference redirectPage = controller.openPortal();
        Test.stopTest();

        Assert.isNotNull(redirectPage, 'Redirect PageReference should not be null');
        Assert.isTrue(redirectPage.getRedirect(), 'Redirect should be set to true');
        Assert.areEqual(
            '/lightning/n/Portal_Login?c__contactIds=' + EncodingUtil.urlEncode(String.valueOf(siddharth.Id), 'UTF-8'),
            redirectPage.getUrl(),
            'Should pass selected Contact Id in c__contactIds query parameter'
        );
    }

    @IsTest
    static void testGetContactsByIdsValid() {
        Contact siddharth = [SELECT Id, Name, Email FROM Contact WHERE LastName = 'Nagargoje' LIMIT 1];

        Test.startTest();
        List<Contact> results = ContactPortalLoginController.getContactsByIds(String.valueOf(siddharth.Id));
        Test.stopTest();

        Assert.areEqual(1, results.size(), 'Should return the matching Contact record');
        Assert.areEqual('Siddharth Nagargoje', results[0].Name, 'Contact Name should match');
        Assert.areEqual('siddharth.nagargoje@example.com', results[0].Email, 'Contact Email should match');
    }

    @IsTest
    static void testGetContactsByIdsBlankAndInvalid() {
        Account acc = [SELECT Id FROM Account LIMIT 1];

        Test.startTest();
        List<Contact> blankResults = ContactPortalLoginController.getContactsByIds('');
        List<Contact> invalidResults = ContactPortalLoginController.getContactsByIds('not-an-id,' + acc.Id);
        Test.stopTest();

        Assert.areEqual(0, blankResults.size(), 'Blank input should return empty list');
        Assert.areEqual(0, invalidResults.size(), 'Non-Contact or malformed IDs should be ignored');
    }
}
