# Pepsi Project — Salesforce Field Service Demo

A Salesforce DX project containing a field-service demo built for the **PepsiVibes** org. It includes a custom tracking object, two Lightning Web Components, supporting Apex, and Pepsi-themed app branding for the Service Console.

## Features

### 1. Route Service Log
A custom object (`Route_Service_Log__c`) that tracks customer site visits.
- 7 custom fields (Customer Contact lookup, Visit Date, Service Type, Status, Duration, Customer Satisfaction, Technician Notes).
- Sample records related to a Contact.

### 2. Completed Service Visits (LWC)
`completedServiceVisits` displays a contact's **completed** Route Service Logs (Visit Date, Status, Technician Notes) in a card layout.
- Apex controller: `CompletedServiceVisitsController`.
- Placed on the Contact record page (standard + Service Console).

### 3. Escalation Wizard (LWC)
`escalationWizard` is a mobile-friendly, multi-step wizard for creating `Escalation_Request__c` records related to a Contact.
- **Step 1:** capture issue details (Contact, summary, description).
- **Step 2:** evaluate urgency. If **Critical**, the record is flagged (`Is_Critical__c`) and a high-priority review **Task** is created for the submitting user's manager.
- Polished confirmation screen with Pepsi-styled theming.
- Apex controller: `EscalationRequestController` (+ test class).
- Surfaced via a "Raise Escalation" tab on the Contact record page (standard + Service Console).

### 4. Pepsi Branding
The Service Console app (`SDO_Service_Console`) is themed with a Pepsi logo content asset and Pepsi-blue navigation.

## Project Structure

```
force-app/main/default/
├── objects/            # Route_Service_Log__c, Escalation_Request__c
├── lwc/                # completedServiceVisits, escalationWizard
├── classes/            # CompletedServiceVisitsController, EscalationRequestController (+ tests)
├── flexipages/         # Contact record pages with the components
├── applications/       # SDO_Service_Console (Pepsi-branded)
└── contentassets/      # Pepsi_Logo
```

## Deploy

```bash
sf project deploy start --source-dir force-app --target-org <your-org-alias>
```

## Run tests

```bash
sf apex run test --class-names EscalationRequestControllerTest --code-coverage --result-format human --target-org <your-org-alias>
```
