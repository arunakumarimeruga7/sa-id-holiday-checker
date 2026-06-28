# SA ID Holiday Checker

A Salesforce Lightning Web Component (LWC) that decodes a South African ID number and displays public holidays for the birth year encoded in the ID.

## What It Does

- Accepts a 13-digit South African ID number as input
- Validates the ID using the Luhn checksum algorithm
- Decodes and displays:
  - Date of Birth
  - Gender
  - SA Citizenship status
  - Search Count (how many times this ID has been searched)

- Fetches and displays South African public holidays for the birth year via the Calendarific API

## Architecture

### Two-Transaction Pattern

To comply with Salesforce's restriction on callouts after DML in the same transaction, the LWC makes two sequential Apex calls:

1. `saveIDRecord` — DML only (decode + upsert record)
2. `fetchHolidays` — callout only (fetch holidays from Calendarific API)

### Components

| Component | Type / Purpose |
|---|---|
| `saIdHolidayChecker` | LWC UI — input, validation, results display |
| `SAIDSearchController` | Apex Controller — exposes methods to LWC |
| `SAIDService` | Apex Service — decodes SA ID, handles DML |
| `CalendarificService` | Apex Service — handles Calendarific API callout |
| `SA_ID_Search__c` | Custom Object — stores decoded ID data and search count |
| `Calendarific_Setting__mdt` | Custom Metadata — stores Calendarific API key securely |
| `Calendarific_API` | Named Credential (Legacy) — stores Calendarific base endpoint URL |

## SA ID Number Format

Format: `YYMMDD GGGG C Z ?`

| Part | Position | Meaning |
|---|---:|---|
| YY | 1–2 | Birth year |
| MM | 3–4 | Birth month |
| DD | 5–6 | Birth day |
| GGGG | 7–10 | Gender (0000–4999 = Female, 5000–9999 = Male) |
| C | 11 | Citizenship (0 = SA Citizen, 1 = Permanent Resident) |
| Z | 12 | Legacy digit (always 8, ignored) |
| ? | 13 | Luhn check digit |

## Usage

- Enter a valid 13-digit SA ID in the component UI and click Search.
- The component will decode the ID, increment the search count (stored in `SA_ID_Search__c`), then fetch and display public holidays for the decoded birth year.

## Notes

- API keys should be stored in `Calendarific_Setting__mdt` (Custom Metadata) and the base URL in the `Calendarific_API` Named Credential to avoid hardcoding secrets.
- The two-transaction pattern separates DML and callouts to comply with Salesforce limits.

---

## Original Salesforce DX Project Guidance

For general Salesforce DX project setup and deployment guidance, see:

- [Salesforce Extensions Documentation](https://developer.salesforce.com/tools/vscode/)
- [Salesforce CLI Setup Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_setup.meta/sfdx_setup/sfdx_setup_intro.htm)
- [Salesforce DX Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/sfdx_dev_intro.htm)
- [Salesforce CLI Command Reference](https://developer.salesforce.com/docs/atlas.en-us.sfdx_cli_reference.meta/sfdx_cli_reference/cli_reference.htm)
