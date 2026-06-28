import { LightningElement, track } from 'lwc';
import saveIDRecord from '@salesforce/apex/SAIDSearchController.saveIDRecord';
import fetchHolidays from '@salesforce/apex/SAIDSearchController.fetchHolidays';

export default class SaIdHolidayChecker extends LightningElement {

    @track idNumber = '';
    @track errorMessage = '';
    @track isLoading = false;
    @track showResults = false;
    @track holidays = [];
    @track decodedDOB = '';
    @track decodedGender = '';
    @track decodedCitizen = '';
    @track searchCount = 0;
    @track birthYear = '';

validateSAID(id) {
    if (!id || id.length !== 13 || !/^\d{13}$/.test(id)) return false;
    
    const month = parseInt(id.substring(2, 4), 10);
    const day = parseInt(id.substring(4, 6), 10);
    if (month < 1 || month > 12 || day < 1 || day > 31) return false;

    // SA ID specific Luhn
    let a = 0;
    let b = '';
    for (let i = 0; i < 12; i += 2) a += parseInt(id[i], 10);
    for (let i = 1; i < 12; i += 2) b += id[i];
    b = String(parseInt(b, 10) * 2);
    for (let i = 0; i < b.length; i++) a += parseInt(b[i], 10);
    return ((10 - (a % 10)) % 10) === parseInt(id[12], 10);
}

    get isSearchDisabled() {
        return !this.validateSAID(this.idNumber);
    }

    get hasHolidays() {
        return this.holidays && this.holidays.length > 0;
    }

    handleIDChange(event) {
        this.idNumber = event.target.value;
        this.showResults = false;
        this.errorMessage = '';

        if (this.idNumber.length === 13 && !this.validateSAID(this.idNumber)) {
            this.errorMessage = 'Invalid SA ID number. Please check and try again.';
        }
    }

    async handleSearch() {
        if (!this.validateSAID(this.idNumber)) return;

        this.isLoading = true;
        this.showResults = false;
        this.errorMessage = '';

        try {
            // Call #1 - DML: decode and save record
            const saveResult = await saveIDRecord({ idNumber: this.idNumber });

            if (!saveResult.success) {
                this.errorMessage = saveResult.error || 'Failed to save record.';
                return;
            }

            const decoded = saveResult.decoded;
            this.decodedDOB = decoded.dateOfBirth;
            this.decodedGender = decoded.gender;
            this.decodedCitizen = decoded.saCitizen ? 'Yes' : 'No';
            this.birthYear = decoded.birthYear;
            this.searchCount = saveResult.searchCount;

            // Call #2 - Callout: fetch holidays for the saved year
            const holidayResult = await fetchHolidays({ year: this.birthYear });

            if (!holidayResult.success) {
                this.errorMessage = holidayResult.error || 'Failed to fetch holidays.';
                return;
            }

            this.holidays = holidayResult.holidays;
            this.showResults = true;

        } catch (error) {
            this.errorMessage = error.body?.message || 'An unexpected error occurred.';
        } finally {
            this.isLoading = false;
        }
    }
}