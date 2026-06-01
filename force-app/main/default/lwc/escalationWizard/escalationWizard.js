import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import submitEscalation from '@salesforce/apex/EscalationRequestController.submitEscalation';

export default class EscalationWizard extends LightningElement {
    @api recordId; // Contact recordId when placed on a Contact record page
    @track currentStep = '1';
    @track isLoading = false;

    // Form data
    contactId = '';
    issueSummary = '';
    issueDescription = '';
    urgencyLevel = '';

    // Result of submission (drives the confirmation screen)
    @track result;

    urgencyOptions = [
        { label: 'Low', value: 'Low' },
        { label: 'Medium', value: 'Medium' },
        { label: 'High', value: 'High' },
        { label: 'Critical', value: 'Critical' }
    ];

    connectedCallback() {
        if (this.recordId) {
            this.contactId = this.recordId;
        }
    }

    get isStepOne() {
        return this.currentStep === '1';
    }

    get isStepTwo() {
        return this.currentStep === '2';
    }

    get isConfirmation() {
        return this.currentStep === '3';
    }

    get isCritical() {
        return this.urgencyLevel === 'Critical';
    }

    get isBackDisabled() {
        return this.currentStep === '1';
    }

    get nextButtonLabel() {
        return this.currentStep === '1' ? 'Next' : 'Submit Escalation';
    }

    get headerTitle() {
        if (this.isConfirmation) {
            return 'Escalation Submitted';
        }
        return 'New Escalation Request';
    }

    get stepLabel() {
        return this.currentStep === '1' ? 'Step 1 of 2' : 'Step 2 of 2';
    }

    // Confirmation helpers
    get confirmationTitle() {
        return this.result && this.result.escalationName
            ? `${this.result.escalationName} created`
            : 'Escalation created';
    }

    get showManagerTask() {
        return this.result && this.result.taskCreated;
    }

    get managerMessage() {
        if (this.result && this.result.taskCreated) {
            return `Review task assigned to ${this.result.managerName}`;
        }
        return this.result ? this.result.message : '';
    }

    get resultIsCritical() {
        return this.result && this.result.isCritical;
    }

    // Field handlers
    handleContactChange(event) {
        const value = event.detail && event.detail.value;
        this.contactId = Array.isArray(value) ? value[0] : value;
    }

    handleIssueSummaryChange(event) {
        this.issueSummary = event.target.value;
    }

    handleIssueDescriptionChange(event) {
        this.issueDescription = event.target.value;
    }

    handleUrgencyChange(event) {
        this.urgencyLevel = event.detail.value;
    }

    // Navigation
    handleBack() {
        if (this.currentStep === '2') {
            this.currentStep = '1';
        }
    }

    handleNext() {
        if (this.currentStep === '1') {
            if (this.validateStepOne()) {
                this.currentStep = '2';
            }
        } else if (this.currentStep === '2') {
            this.handleSubmit();
        }
    }

    validateStepOne() {
        if (!this.contactId) {
            this.showToast('Missing information', 'Please select a Contact.', 'warning');
            return false;
        }
        if (!this.issueSummary || this.issueSummary.trim() === '') {
            this.showToast('Missing information', 'Please enter an Issue Summary.', 'warning');
            return false;
        }
        return true;
    }

    handleSubmit() {
        if (!this.urgencyLevel) {
            this.showToast('Missing information', 'Please select an Urgency Level.', 'warning');
            return;
        }

        this.isLoading = true;
        submitEscalation({
            contactId: this.contactId,
            issueSummary: this.issueSummary,
            issueDescription: this.issueDescription,
            urgencyLevel: this.urgencyLevel
        })
            .then((res) => {
                this.result = res;
                this.currentStep = '3';
                this.showToast('Success', res.message, res.isCritical ? 'warning' : 'success');
            })
            .catch((error) => {
                const msg = error && error.body && error.body.message
                    ? error.body.message
                    : 'An unexpected error occurred.';
                this.showToast('Error', msg, 'error');
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    handleCreateAnother() {
        this.currentStep = '1';
        this.result = undefined;
        if (!this.recordId) {
            this.contactId = '';
        }
        this.issueSummary = '';
        this.issueDescription = '';
        this.urgencyLevel = '';
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({ title, message, variant })
        );
    }
}
