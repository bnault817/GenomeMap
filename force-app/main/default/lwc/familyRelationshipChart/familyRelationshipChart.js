/**
 * Family Relationship Chart – Lightning Web Component
 *
 * Renders a family tree around a target individual (Person Account). Data comes from
 * FamilyRelationshipChartController.getChartData(). Relationships are read from
 * AccountContactRelation (Roles) and grouped into parents, spouse(s), children, siblings,
 * and extended family for layout.
 *
 * Public API:
 *   @api recordId – Set by the runtime when placed on a record page (Account or Contact).
 *
 * Interaction:
 *   - Single-click a related card: re-center the chart on that person (drill-in).
 *   - Single-click the Target Individual card when drilled in: return to page record.
 *   - Double-click any card: navigate to that Account record.
 *   - Click the header (center name): navigate to current center's record.
 */

import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getChartData from '@salesforce/apex/FamilyRelationshipChartController.getChartData';

/** Delay (ms) before treating a single click as drill-in (to distinguish from double-click). */
const CLICK_DELAY_MS = 250;

export default class FamilyRelationshipChart extends NavigationMixin(LightningElement) {
    _recordId;

    center = null;
    related = [];
    error;

    /** When set, chart is centered on this account (single-click drill). When null, use recordId. */
    _centerAccountId = null;

    _clickTimeout = null;

    @api get recordId() {
        return this._recordId;
    }
    set recordId(value) {
        this._recordId = value;
        if (value) this._centerAccountId = null;
    }

    get effectiveAccountId() {
        return this._centerAccountId != null ? this._centerAccountId : this._recordId;
    }

    @wire(getChartData, { accountId: '$effectiveAccountId' })
    wiredChartData({ error, data }) {
        if (data) {
            this.error = undefined;
            this.center = data.center;
            this.related = (data.related || []).map((person) => ({
                ...person,
                cardClass: this.getCardClass(person)
            }));
        } else if (error) {
            this.error = error.body?.message || String(error);
            this.center = null;
            this.related = [];
        }
    }

    disconnectedCallback() {
        if (this._clickTimeout) clearTimeout(this._clickTimeout);
    }

    get hasCenter() {
        return this.center != null;
    }

    get hasRelated() {
        return this.related && this.related.length > 0;
    }

    get centerPerson() {
        return this.center;
    }

    get relatedPeople() {
        return this.related;
    }

    /** Inferred: parents (Mother, Father, etc.) – vertically above center. */
    get parents() {
        return (this.related || []).filter((p) => p.roleCategory === 'parent');
    }

    /** Inferred: spouse (Spouse, Ex Spouse, Husband, Wife) – linked horizontally to center. */
    get spousePeople() {
        return (this.related || []).filter((p) => p.roleCategory === 'spouse');
    }

    /** Inferred: children – vertically below center as Child. */
    get children() {
        return (this.related || []).filter((p) => p.roleCategory === 'child');
    }

    /** Inferred: siblings – vertically below, linked to sibling. */
    get siblings() {
        return (this.related || []).filter((p) => p.roleCategory === 'sibling');
    }

    /** Inferred: extended (Aunt, Uncle, Cousin, etc.). */
    get extended() {
        return (this.related || []).filter((p) => p.roleCategory === 'extended');
    }

    get hasParents() {
        return this.parents.length > 0;
    }

    get hasSpousePeople() {
        return this.spousePeople.length > 0;
    }

    get hasChildren() {
        return this.children.length > 0;
    }

    get hasSiblings() {
        return this.siblings.length > 0;
    }

    get hasExtended() {
        return this.extended.length > 0;
    }

    get hasNoRecordId() {
        return !this._recordId;
    }

    get showNoDataMessage() {
        return this._recordId && !this.center && !this.error;
    }

    /** Center loaded but no related people (no AccountContactRelation rows for this Account). */
    get showNoRelationshipsHint() {
        return this.hasCenter && this._recordId && this.related.length === 0 && !this.error;
    }

    /** True when chart is showing a different person than the page record (user single-clicked to re-center). */
    get isDrilledIn() {
        return this._centerAccountId != null && this._centerAccountId !== this._recordId;
    }

    /**
     * Returns CSS classes for a person card based on familyType (Immediate / Extended / Other).
     * @param {Object} person - Related person with familyType from Apex.
     * @returns {string} Class string for the card element (e.g. 'card family-type-immediate').
     */
    getCardClass(person) {
        if (!person || !person.familyType) return 'card family-type-other';
        if (person.familyType === 'Immediate Family') return 'card family-type-immediate';
        if (person.familyType === 'Extended Family') return 'card family-type-extended';
        return 'card family-type-other';
    }

    /** Navigate to the current center's record (used by header and double-click). */
    handleAccountClick() {
        const id = this.center?.id || this.effectiveAccountId;
        if (id) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: id,
                    objectApiName: 'Account',
                    actionName: 'view'
                }
            });
        }
    }

    /** Single click on center card: go back to page record if drilled in; else no-op. */
    handleCenterCardClick() {
        if (this.isDrilledIn) {
            this._centerAccountId = null;
        }
    }

    handleAccountKeyDown(event) {
        if (event.key === 'Enter' || event.key === ' ') {
            event.preventDefault();
            this.handleAccountClick();
        }
    }

    /** Single click: re-center chart on this person. */
    handleRelatedCardClick(event) {
        const accountId = event.currentTarget?.dataset?.accountId;
        if (!accountId) return;
        if (this._clickTimeout) clearTimeout(this._clickTimeout);
        this._clickTimeout = setTimeout(() => {
            this._clickTimeout = null;
            this._centerAccountId = accountId;
        }, CLICK_DELAY_MS);
    }

    /** Double click: navigate to this person's record. */
    handleRelatedCardDblClick(event) {
        if (this._clickTimeout) {
            clearTimeout(this._clickTimeout);
            this._clickTimeout = null;
        }
        const accountId = event.currentTarget?.dataset?.accountId;
        if (accountId) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: accountId,
                    objectApiName: 'Account',
                    actionName: 'view'
                }
            });
        }
    }

    handleRelatedCardKeyDown(event) {
        if (event.key === 'Enter' || event.key === ' ') {
            event.preventDefault();
            event.currentTarget.click();
        }
    }

    /** Double click on center card: navigate to current center's record. */
    handleCenterCardDblClick() {
        this.handleAccountClick();
    }

    /** @param {string} value - Phone number. @returns {string} Value or em dash if empty. */
    formatPhone(value) {
        return value || '—';
    }

    /** @param {string} value - Email. @returns {string} Value or em dash if empty. */
    formatEmail(value) {
        return value || '—';
    }
}
