/**
 * @description Controller extension and Lightning service for the Contact "Login to portal"
 *              list view button and Portal Login Lightning page.
 */
public with sharing class ContactPortalLoginController {
    private final ApexPages.StandardSetController stdSetController;

    /**
     * @description Constructs the StandardSetController extension for Contact list view actions.
     * @param stdSetController StandardSetController supplied by the Visualforce list view page.
     */
    public ContactPortalLoginController(ApexPages.StandardSetController stdSetController) {
        this.stdSetController = stdSetController;
    }

    /**
     * @description Redirects the user from the Contact list view button to the Portal Login Lightning page,
     *              forwarding any selected Contact IDs as a URL state parameter.
     * @return PageReference pointing to the Portal_Login Lightning tab.
     */
    public PageReference openPortal() {
        String targetUrl = '/lightning/n/Portal_Login';
        List<String> selectedIds = new List<String>();

        if (this.stdSetController != null) {
            List<SObject> selectedRecords = this.stdSetController.getSelected();
            if (selectedRecords != null) {
                for (SObject record : selectedRecords) {
                    if (record != null && record.Id != null) {
                        selectedIds.add(String.valueOf(record.Id));
                    }
                }
            }
        }

        if (!selectedIds.isEmpty()) {
            targetUrl += '?c__contactIds=' + EncodingUtil.urlEncode(String.join(selectedIds, ','), 'UTF-8');
        }

        PageReference redirectRef = new PageReference(targetUrl);
        redirectRef.setRedirect(true);
        return redirectRef;
    }

    /**
     * @description Retrieves Contact details for the specified comma-separated Contact IDs.
     * @param contactIdsCsv Comma-separated Contact record IDs.
     * @return List of Contact records accessible to the current user.
     */
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContactsByIds(String contactIdsCsv) {
        try {
            if (String.isBlank(contactIdsCsv)) {
                return new List<Contact>();
            }

            Set<Id> validContactIds = new Set<Id>();
            for (String rawId : contactIdsCsv.split(',')) {
                String trimmedId = rawId != null ? rawId.trim() : '';
                if (String.isNotBlank(trimmedId)) {
                    try {
                        Id parsedId = Id.valueOf(trimmedId);
                        if (parsedId.getSObjectType() == Contact.SObjectType) {
                            validContactIds.add(parsedId);
                        }
                    } catch (StringException ex) {
                        // Ignore malformed ID tokens rather than failing the entire lookup
                        System.debug(LoggingLevel.FINE, 'Skipping invalid Contact Id token: ' + trimmedId);
                    }
                }
            }

            if (validContactIds.isEmpty()) {
                return new List<Contact>();
            }

            return [
                SELECT Id, Name, FirstName, LastName, Email, Phone, Title, Department, Account.Name
                FROM Contact
                WHERE Id IN :validContactIds
                WITH USER_MODE
                ORDER BY Name ASC
                LIMIT 200
            ];
        } catch (Exception e) {
            AuraHandledException ex = new AuraHandledException('Error loading portal contact details: ' + e.getMessage());
            ex.setMessage('Error loading portal contact details: ' + e.getMessage());
            throw ex;
        }
    }
}
