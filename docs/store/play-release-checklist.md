# Google Play release checklist

Nothing here has been submitted. The owner does every step in Play Console.

## Build

- [ ] First release without `READ_SMS`: leave the repository variable
      `DAFTARY_SMS_IMPORT_RELEASE` unset. Paste and share still work
- [ ] Build an app bundle (`flutter build appbundle`). The release workflow
      builds APKs only
- [ ] Confirm the application ID `com.daftary.daftary`. It cannot change after
      the first upload

## Listing and policy

- [ ] Publish [privacy-policy.md](privacy-policy.md) at a public URL
- [ ] Publish a web page where a user can ask for account and data deletion
      ([policy](https://support.google.com/googleplay/android-developer/answer/13327111)).
      Linking an email creates an account, so this applies
- [ ] Fill in Data safety from the table below
- [ ] Add support contact, screenshots and descriptions in Arabic and English

| Data | Collected | Why |
| --- | --- | --- |
| Email | Only if linked | Restore, second device |
| Names, phone numbers, notes about people | Only with backup on | Backup |
| Financial records | Only with backup on | Backup |
| Device and performance diagnostics | By ML Kit when scanning ([disclosure](https://developers.google.com/ml-kit/android-data-disclosure)) | Library diagnostics |
| Questions and figures sent to an AI provider | Only with the assistant on | Answering |

## Known gap to fix first

- [ ] "Delete my data" keeps the cloud copy when sync is switched off
      (`SupabaseCloudCopyEraser`). Tell the user, or offer to delete it

## Later: SMS access

- [ ] Clear gates OQ5 and OQ6 (spec 023, T160) on real phones
- [ ] Submit the SMS permissions declaration as "SMS-based money management"
      ([policy](https://support.google.com/googleplay/android-developer/answer/10208820))
