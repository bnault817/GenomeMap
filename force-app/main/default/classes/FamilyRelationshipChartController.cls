/**
 * @description Controller for the Family Relationship Chart LWC. Provides chart data (center person
 *   and related contacts) from Account and AccountContactRelation. Supports both Person Account Id
 *   and Contact Id as input; when a Contact Id is passed, the Contact's AccountId is used as the
 *   center Person Account.
 * @author GenomeMap
 *
 * DATA MODEL:
 * - Center: Person Account (Account with Person Account enabled). Fields used: Name, Phone,
 *   PersonMobilePhone, PersonEmail.
 * - Related people: Contacts linked via AccountContactRelation (AccountId = center, ContactId =
 *   contact, Roles = relationship label). Roles values (e.g. Mother, Child, Spouse) are used to
 *   derive familyType (Immediate Family | Extended Family | Other) and roleCategory (parent |
 *   spouse | child | sibling | extended) for layout and styling in the LWC.
 */
public with sharing class FamilyRelationshipChartController {

    /**
     * Wrapper for the center person (Account/PersonAccount).
     */
    public class CenterPerson {
        @AuraEnabled public String id;
        @AuraEnabled public String name;
        @AuraEnabled public String phone;
        @AuraEnabled public String mobilePhone;
        @AuraEnabled public String email;
    }

    /**
     * Wrapper for a related person (from Contact via AccountContactRelation).
     */
    public class RelatedPerson {
        @AuraEnabled public String id;
        @AuraEnabled public String accountId;   // Person Account to drill into
        @AuraEnabled public String name;
        @AuraEnabled public String phone;
        @AuraEnabled public String mobilePhone;
        @AuraEnabled public String email;
        @AuraEnabled public String relationType;   // from AccountContactRelation.Roles
        @AuraEnabled public String familyType;    // Immediate Family | Extended Family | Other (inferred for styling)
        @AuraEnabled public String roleCategory;  // parent | spouse | child | sibling | extended (inferred for layout)
    }

    /**
     * Root response for the chart.
     */
    public class ChartData {
        @AuraEnabled public CenterPerson center;
        @AuraEnabled public List<RelatedPerson> related;
    }

    /**
     * @description Fetches chart data for the Family Relationship Chart LWC.
     * @param accountId Either a Person Account Id or a Contact Id. If Contact Id, the method
     *   resolves Contact.AccountId and uses that as the center Account.
     * @return ChartData Center person (from Account) and list of related people (from
     *   AccountContactRelation + Contact). Returns empty center and related list if accountId is
     *   null, or if the Contact has no AccountId, or if no Account is found for the resolved Id.
     */
    @AuraEnabled(cacheable=true)
    public static ChartData getChartData(Id accountId) {
        if (accountId == null) {
            ChartData emptyData = new ChartData();
            emptyData.center = null;
            emptyData.related = new List<RelatedPerson>();
            return emptyData;
        }

        Id centerAccountId = accountId;
        if (accountId.getSObjectType() == Contact.SObjectType) {
            List<Contact> contacts = [SELECT AccountId FROM Contact WHERE Id = :accountId LIMIT 1];
            if (contacts.isEmpty() || contacts[0].AccountId == null) {
                ChartData emptyData = new ChartData();
                emptyData.center = null;
                emptyData.related = new List<RelatedPerson>();
                return emptyData;
            }
            centerAccountId = contacts[0].AccountId;
        }

        ChartData data = new ChartData();
        data.related = new List<RelatedPerson>();

        // Query center Account (PersonAccount): Name, Phone, PersonMobilePhone, PersonEmail
        List<Account> accounts = [
            SELECT Id, Name, Phone, PersonMobilePhone, PersonEmail
            FROM Account
            WHERE Id = :centerAccountId
            LIMIT 1
        ];
        if (accounts.isEmpty()) {
            data.center = null;
            return data;
        }
        Account acc = accounts[0];
        data.center = new CenterPerson();
        data.center.id = acc.Id;
        data.center.name = acc.Name;
        data.center.phone = acc.Phone;
        data.center.mobilePhone = acc.PersonMobilePhone != null ? acc.PersonMobilePhone : acc.Phone;
        data.center.email = acc.PersonEmail;

        // Query AccountContactRelations for this Account with Contact details.
        // Roles = relationship type picklist (e.g. Mother, Caretaker, Child).
        List<AccountContactRelation> relations = [
            SELECT Id, ContactId, Roles,
                   Contact.Name, Contact.Phone, Contact.MobilePhone, Contact.Email, Contact.AccountId
            FROM AccountContactRelation
            WHERE AccountId = :centerAccountId
            AND ContactId != null
        ];

        for (AccountContactRelation acr : relations) {
            RelatedPerson rp = new RelatedPerson();
            rp.id = acr.ContactId;
            rp.accountId = acr.Contact != null ? acr.Contact.AccountId : null;
            rp.name = acr.Contact != null ? acr.Contact.Name : '';
            rp.phone = acr.Contact != null ? acr.Contact.Phone : null;
            rp.mobilePhone = acr.Contact != null ? acr.Contact.MobilePhone : null;
            rp.email = acr.Contact != null ? acr.Contact.Email : null;
            String roleValue = acr.Roles != null ? acr.Roles : '';
            rp.relationType = String.isNotBlank(roleValue) ? roleValue : 'Related';
            rp.familyType = deriveFamilyType(roleValue);
            rp.roleCategory = deriveRoleCategory(roleValue);
            data.related.add(rp);
        }

        return data;
    }

    /**
     * @description Infers family type from ACR Roles for LWC styling (Immediate = green,
     *   Extended = yellow, Other = grey).
     * @param roles AccountContactRelation.Roles value (e.g. "Mother", "Aunt").
     * @return 'Immediate Family' | 'Extended Family' | 'Other'.
     */
    private static String deriveFamilyType(String roles) {
        if (String.isBlank(roles)) return 'Other';
        String r = roles.toLowerCase();
        if (r.contains('mother') || r.contains('father') || r.contains('parent') ||
            r.contains('child') || r.contains('son') || r.contains('daughter') ||
            r.contains('spouse') || r.contains('husband') || r.contains('wife') ||
            r.contains('sibling') || r.contains('brother') || r.contains('sister')) {
            return 'Immediate Family';
        }
        if (r.contains('aunt') || r.contains('uncle') || r.contains('cousin') ||
            r.contains('grandparent') || r.contains('grandchild') || r.contains('niece') || r.contains('nephew')) {
            return 'Extended Family';
        }
        return 'Other';
    }

    /**
     * @description Infers role category from ACR Roles for chart layout (parent above center,
     *   spouse horizontal, child/sibling/extended below).
     * @param roles AccountContactRelation.Roles value.
     * @return 'parent' | 'spouse' | 'child' | 'sibling' | 'extended'.
     */
    private static String deriveRoleCategory(String roles) {
        if (String.isBlank(roles)) return 'extended';
        String r = roles.toLowerCase();
        if (r.contains('mother') || r.contains('father') || r.contains('parent')) return 'parent';
        if (r.contains('spouse') || r.contains('husband') || r.contains('wife') || r.contains('ex spouse')) return 'spouse';
        if (r.contains('child') || r.contains('son') || r.contains('daughter')) return 'child';
        if (r.contains('sibling') || r.contains('brother') || r.contains('sister')) return 'sibling';
        return 'extended';
    }
}
