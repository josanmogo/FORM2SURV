# FORM2SURV Quick-Start Guide

FORM2SURV is a supervised first-pass digitisation toolkit. It does not support autonomous incorporation of AI-generated values into official surveillance systems.

## 1. Privacy and Governance

Use only synthetic or appropriately de-identified case report forms unless you are authorised to use the configured institutional environment. Confirm both the public demonstration warning and the human-verification acknowledgement before preparing pages.

## 2. Upload

Choose one input route:

- saved image files: JPG, JPEG, HEIF, or HEIC;
- one PDF;
- direct phone-camera capture where supported by the browser.

Declare the expected number of CRF pages before uploading.

## 3. Page Preparation

Confirm page count, page order, orientation, and quality. The app reports basic image dimensions, file size, and warnings that may indicate low-quality images.

## 4. Extraction

Run AI-assisted extraction only after pages are prepared. Outputs are provisional until reviewed by a human reviewer.

## 5. Verification

Compare every extracted field with the source CRF. Pay particular attention to priority verification fields such as dates and handwritten numeric values.

## 6. Approval

Approval requires reviewer ID, all-page review confirmation, field comparison confirmation, and resolution of uncertain fields. Approved records are locked into an approved JSON payload.

## 7. JSON Download

Download approved JSON only after human approval. The JSON contains approval metadata and the reviewed record.

## 8. CSV Consolidation

Build a consolidated CSV database from approved session records or previously approved FORM2SURV JSON files.

## 9. Limitations

The app is a capstone product demonstration. External validation, operational workflow evaluation, cost analysis, and authorised deployment governance are required before routine use with identifiable surveillance data.
