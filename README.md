# GenomeMap – Family Relationship Chart

Salesforce DX project containing a **Family Relationship Chart** Lightning Web Component (LWC) that displays a target individual and their related contacts in a tree layout. Relationships are driven by **AccountContactRelation** (Account–Contact), with support for Person Accounts.

---

## What’s in this project

| Component | Description |
|-----------|-------------|
| **familyRelationshipChart** (LWC) | Record-page component that renders a family tree: center person (Target Individual), parents, spouse(s), children, siblings, and extended family. Single-click recenters the chart; double-click navigates to the record. |
| **FamilyRelationshipChartController** (Apex) | `@AuraEnabled(cacheable=true)` method that returns the center Account/Person Account and related Contacts from AccountContactRelation, with derived role categories and family types for layout and styling. |

---

## Data model

- **Center record**: A **Person Account** (Account with Person Account enabled). The component can be placed on an **Account** (Person Account) or **Contact** record page; when placed on a Contact page, the controller uses `Contact.AccountId` as the center Account.
- **Relationships**: Stored in the standard object **AccountContactRelation**:
  - `AccountId` = the Person Account (center or related household).
  - `ContactId` = the related Contact.
  - `Roles` = relationship label (e.g. Mother, Father, Child, Spouse, Sibling, Aunt, Uncle). Used to infer **family type** (Immediate / Extended / Other) and **role category** (parent, spouse, child, sibling, extended) for layout and CSS.

**Required org setup**

- Person Accounts enabled.
- AccountContactRelation in use (available in Enterprise and Unlimited editions).
- Account Contact Relations created and **Roles** populated for each relationship you want on the chart.

---

## Deployment

1. **Set default org** (if needed):
   ```bash
   cd GenomeMap
   sf config set target-org <your-org-alias>
   ```

2. **Deploy source**:
   ```bash
   sf project deploy start --source-dir force-app
   ```
   Or use **Deploy Source to Org** from the Salesforce extension in Cursor/VS Code (Command Palette or right‑click `force-app`).

3. **Add the component to a record page**:
   - Edit an Account (Person Account) or Contact record page in Lightning App Builder.
   - Add the **Family Relationship Chart** component (under Custom or the section where your LWCs appear).
   - Save and activate.

---

## Component behavior

- **recordId**: Passed automatically when the component is on a record page (Account or Contact).
- **Single-click** a related person’s card: chart recenters on that person (drill-in). Single-click the **Target Individual** card when drilled in to return to the page record.
- **Double-click** any card: navigate to that Account record.
- **Header** (center person name): click to open the current center’s record.

---

## Project structure

```
GenomeMap/
├── force-app/main/default/
│   ├── classes/
│   │   └── FamilyRelationshipChartController.cls   # Apex API for chart data
│   └── lwc/
│       └── familyRelationshipChart/                # LWC bundle (js, html, css, meta)
├── .vscode/                                         # Recommended extensions, settings
├── sfdx-project.json                                # DX project config
└── README.md                                        # This file
```

---

## Resources

- [Salesforce DX Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/sfdx_dev_intro.htm)
- [Lightning Web Components](https://developer.salesforce.com/docs/component-library/documentation/en/lwc)
- [AccountContactRelation](https://developer.salesforce.com/docs/atlas.en-us.object_reference.meta/object_reference/sforce_api_objects_accountcontactrelation.htm)
# GenomeMap
