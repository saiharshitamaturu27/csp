# Project memory

## Product intent & audience

- Healthcare management web app (Vite + React) with four role-based user types: Patient, ASHA Worker, Doctor, Administrator.
- Role-based access controls determine visible modules; patients see only their own records; staff roles see facility-wide data.
- Core domain modules: Dashboard/Home (My Health), Patients, Appointments (with video "Join Call"), Consultations, Maternal Care, Vaccinations, Government Schemes, Health Education, Feedback, Inventory (medicine stock), Reports & Analytics.
- Patient-facing modules: My Health, Appointments (with video consultations), Consultations, Maternal Care, Vaccinations, Government Schemes, Health Education, Feedback.
- Global features for all roles: AI assistant, language switcher (multilingual support implied).

## Brand personality & voice

- Not yet specified.

## Visual design & UX direction

- Menu-driven navigation with per-role module visibility; video-call entry points: doctor's Appointments screen and patient's My Health home screen under upcoming visits — both open the same video room (camera, mic, chat, AI assistant).
- No explicit visual identity (colors, typography) captured yet.

## Decisions, constraints & rationale

- Inventory is restricted to ASHA Workers and Administrators only; hidden from Patients and Doctors (both in menu and via direct page access). This reverses an earlier config where doctors had inventory access.
- Reports & Analytics restricted to Doctors only (not visible to Administrators).
- Doctors have the broadest staff access; ASHA Workers mirror doctors minus Reports.
- Video consultations enabled for both Doctor and Patient roles.
- Database role constraint now allows all four user types including "patient"; signup auto-creates profile and linked patient record via a database trigger. Signup errors are surfaced in the UI rather than failing silently (silent failures previously left patients with an empty menu).

## Open questions & assumptions

- Whether Administrators should gain Reports & Analytics access (flagged as possible change).
- Whether Inventory visibility for ASHA Workers vs Administrators needs further tuning (current: both have it).
- No authoritative `.bolt/prompt` exists; role/module split is inferred from current implementation and may evolve.