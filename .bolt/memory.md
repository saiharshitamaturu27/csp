# Project memory

## Product intent & audience

- Healthcare management web app (Vite + React) with four role-based user types: Patient, ASHA Worker, Doctor, Administrator.
- Role-based access controls determine visible left-side menu modules.
- Core domain modules: Dashboard/Home (My Health), Patients, Appointments (with video "Join Call"), Consultations, Maternal Care, Vaccinations, Inventory (medicine stock), Government Schemes, Health Education, Feedback.
- Global features for all roles: AI assistant, language switcher (multilingual support implied).

## Brand personality & voice

- Not yet specified.

## Visual design & UX direction

- Menu-driven left-side navigation with per-role module visibility; video-call entry points: doctor's Appointments screen and patient's My Health home screen under upcoming visits — both open the same video room (camera, mic, chat, AI assistant).
- No explicit visual identity (colors, typography) captured yet.

## Decisions, constraints & rationale

- Patient left-side menu now matches the ASHA worker's menu: Patients and Inventory were added at the user's request. Patients previously lacked these two items. Patients still don't see doctor-only Reports & Analytics.
- Inventory: previously restricted to ASHA Workers and Administrators only; now also visible to Patients per user request (supersedes earlier constraint).
- Doctors have the broadest access; ASHA Workers mirror doctors minus Reports & Analytics.
- Video consultations enabled for both Doctor and Patient roles.
- Database role constraint allows all four user types including "patient"; signup auto-creates profile and linked patient record via a database trigger. Signup errors are surfaced in the UI rather than failing silently (silent failures previously left patients with an empty menu).

## Open questions & assumptions

- Whether patient access to the Patients list and Inventory should be read-only or scoped to their own records (data-privacy/security implication not yet clarified).
- Whether Administrators should gain Reports & Analytics access (flagged as possible change).
- Whether ASHA Worker vs Administrator Inventory permissions need tuning (both currently have it).
- No authoritative `.bolt/prompt` exists; role/module split is inferred from current implementation and may evolve.