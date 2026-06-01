import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import getCompletedVisits from '@salesforce/apex/CompletedServiceVisitsController.getCompletedVisits';

export default class CompletedServiceVisits extends LightningElement {
    @api recordId;
    visits = [];
    error;
    isLoading = true;

    @wire(getRecord, { recordId: '$recordId', fields: ['Contact.Id'] })
    contact;

    @wire(getCompletedVisits, { contactId: '$recordId' })
    wiredVisits({ error, data }) {
        this.isLoading = false;
        if (data) {
            this.visits = data.map(visit => ({
                id: visit.Id,
                name: visit.Name,
                visitDate: this.formatDate(visit.Visit_Date__c),
                status: visit.Status__c,
                notes: visit.Technician_Notes__c
            }));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.visits = [];
        }
    }

    formatDate(dateTimeString) {
        if (!dateTimeString) return '';
        const date = new Date(dateTimeString);
        return date.toLocaleDateString('en-US', {
            year: 'numeric',
            month: 'short',
            day: 'numeric',
            hour: '2-digit',
            minute: '2-digit'
        });
    }

    get hasVisits() {
        return this.visits && this.visits.length > 0;
    }

    get noVisitsMessage() {
        return 'No completed service visits found for this contact.';
    }
}