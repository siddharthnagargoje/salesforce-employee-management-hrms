import { createElement } from '@lwc/engine-dom';
import { CurrentPageReference } from 'lightning/navigation';
import PortalLogin from 'c/portalLogin';
import getContactsByIds from '@salesforce/apex/ContactPortalLoginController.getContactsByIds';

jest.mock(
    '@salesforce/apex/ContactPortalLoginController.getContactsByIds',
    () => {
        const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
        return {
            default: createApexTestWireAdapter(jest.fn())
        };
    },
    { virtual: true }
);

const MOCK_CONTACTS = [
    {
        Id: '003000000000001AAA',
        Name: 'Siddharth Nagargoje',
        Email: 'siddharth.nagargoje@example.com',
        Phone: '9876543210',
        Title: 'Portal User',
        Account: {
            Name: 'HRMS Portal Account'
        }
    }
];

function flushPromises() {
    return Promise.resolve();
}

describe('c-portal-login', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('renders welcome state when no contactIds are provided', async () => {
        const element = createElement('c-portal-login', {
            is: PortalLogin
        });
        document.body.appendChild(element);

        CurrentPageReference.emit({
            type: 'standard__navItemPage',
            attributes: { apiName: 'Portal_Login' },
            state: {}
        });

        await flushPromises();

        const emptyState = element.shadowRoot.querySelector('.empty-state');
        expect(emptyState).not.toBeNull();
        expect(emptyState.textContent).toContain('Welcome to Portal Login');
    });

    it('renders selected contact details when c__contactIds is present', async () => {
        const element = createElement('c-portal-login', {
            is: PortalLogin
        });
        document.body.appendChild(element);

        CurrentPageReference.emit({
            type: 'standard__navItemPage',
            attributes: { apiName: 'Portal_Login' },
            state: { c__contactIds: '003000000000001AAA' }
        });

        await flushPromises();
        getContactsByIds.emit(MOCK_CONTACTS);
        await flushPromises();

        const cards = element.shadowRoot.querySelectorAll('.contact-card');
        expect(cards).toHaveLength(1);
        expect(cards[0].textContent).toContain('Siddharth Nagargoje');
        expect(cards[0].textContent).toContain('siddharth.nagargoje@example.com');
        expect(cards[0].textContent).toContain('HRMS Portal Account');
    });

    it('renders error alert when Apex wire emits an error', async () => {
        const element = createElement('c-portal-login', {
            is: PortalLogin
        });
        document.body.appendChild(element);

        CurrentPageReference.emit({
            type: 'standard__navItemPage',
            attributes: { apiName: 'Portal_Login' },
            state: { c__contactIds: '003000000000001AAA' }
        });

        await flushPromises();
        getContactsByIds.error({ body: { message: 'Access denied' } });
        await flushPromises();

        const alert = element.shadowRoot.querySelector('.slds-alert_error');
        expect(alert).not.toBeNull();
        expect(alert.textContent).toContain('Access denied');
    });
});
