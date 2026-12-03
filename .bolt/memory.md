# Project memory

## Product intent & audience

- Healthcare management web app (Vite + React) with four role-based user types: Patient, ASHA Worker, Doctor, Administrator.
- Role-based access controls determine visible modules; patients see only their own records; staff roles see facility-wide data.
- Core domain modules: Dashboard/Home (My Health), Patients, Appointments (with video "Join Call"), Consultations, Maternal Care, Vaccinations, Government Schemes, Health Education, Feedback, Inventory (medicine stock), Reports & Analytics.
- Global features for all roles: AI assistant, language switcher (multilingual support implied).

## Brand personality & voice

- Not yet specified.

## Visual design & UX direction

- Menu-driven navigation with per-role module visibility; video-call entry point surfaced on patient home screen for appointments.
- No explicit visual identity (colors, typography) captured yet.

## Decisions, constraints & rationale

- Reports & Analytics restricted to Doctors only (not visible to Administrators).
- Inventory visible to ASHA Workers, Doctors, and Administrators; hidden from Patients.
- Doctors have the broadest staff access; ASHA Workers mirror doctors minus Reports.
- Administrators lack Reports & Analytics under current config.

## Open questions & assumptions

- Whether Administrators should gain Reports & Analytics access (flagged as possible change).
- Whether Inventory should be hidden from ASHA Workers (flagged as possible change).
- No authoritative `.bolt/prompt` exists; role/module split is inferred from current implementation and may evolve.