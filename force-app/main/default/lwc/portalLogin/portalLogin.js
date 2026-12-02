import { LightningElement, wire } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import getContactsByIds from '@salesforce/apex/ContactPortalLoginController.getContactsByIds';

export default class PortalLogin extends NavigationMixin(LightningElement) {
    contactIdsParam = '';
    contacts = [];
    errorMessage = '';
    isLoading = false;

    @wire(CurrentPageReference)
    handlePageReference(pageRef) {
        const idsFromState = pageRef?.state?.c__contactIds || '';
        if (idsFromState !== this.contactIdsParam) {
            this.contactIdsParam = idsFromState;
            this.errorMessage = '';
            this.isLoading = Boolean(this.contactIdsParam);
            if (!this.contactIdsParam) {
                this.contacts = [];
            }
        }
    }

    @wire(getContactsByIds, { contactIdsCsv: '$contactIdsParam' })
    wiredContacts({ data, error }) {
        if (!this.contactIdsParam) {
            this.isLoading = false;
            this.contacts = [];
            return;
        }

        if (data) {
            this.contacts = data.map((contact) => ({
                id: contact.Id,
                name: contact.Name,
                email: contact.Email || '--',
                phone: contact.Phone || '--',
                title: contact.Title || '--',
                accountName: contact.Account ? contact.Account.Name : '--'
            }));
            this.errorMessage = '';
            this.isLoading = false;
        } else if (error) {
            this.contacts = [];
            this.errorMessage =
                error?.body?.message || 'Unable to load selected contact details.';
            this.isLoading = false;
        }
    }

    get hasContacts() {
        return this.contacts.length > 0;
    }

    get hasError() {
        return Boolean(this.errorMessage);
    }

    get showEmptySelectionNote() {
        return !this.isLoading && !this.hasError && !this.hasContacts;
    }

    handleBackToContacts() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Contact',
                actionName: 'list'
            },
            state: {
                filterName: 'Recent'
            }
        });
    }
}
