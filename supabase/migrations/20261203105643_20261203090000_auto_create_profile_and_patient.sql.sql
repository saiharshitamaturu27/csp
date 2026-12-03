/*
# Fix patient signups: allow 'patient' role and auto-create profile

1. Purpose
- Fixes a bug where signing up as a Patient created a login but no profile row,
  so the app could not determine the user's role and showed an empty screen.
- Root cause: the `profiles.role` check constraint only allowed 'asha',
  'doctor', 'admin'. Any signup with role 'patient' failed the constraint and
  the profile was never saved.

2. Modified Tables
- `profiles`: the role check constraint now also allows 'patient'. No columns
  added or removed; existing rows are untouched.

3. New Functions
- `public.handle_new_user()` — SECURITY DEFINER trigger function that runs on
  every new signup. It:
  a) inserts a `profiles` row from the signup metadata (full_name, role, phone,
     facility, language),
  b) if the role is 'patient', also inserts a `patients` row owned by that user
     so the patient home screen has a record to show.

4. Security
- The trigger runs as SECURITY DEFINER because it fires during signup before a
  normal RLS session exists; it only writes the new user's own rows from their
  own metadata.
- No grants or policies changed; RLS on profiles/patients is unchanged.

5. Backfill
- Auth users missing a profile (signups made while the bug was live) get one
  created from their stored metadata, including a patient record for patients.
*/

ALTER TABLE public.profiles
  DROP CONSTRAINT profiles_role_check;

ALTER TABLE public.profiles
  ADD CONSTRAINT profiles_role_check
  CHECK (role = ANY (ARRAY['asha'::text, 'doctor'::text, 'admin'::text, 'patient'::text]));

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  user_role text;
BEGIN
  user_role := COALESCE(new.raw_user_meta_data->>'role', 'patient');

  INSERT INTO public.profiles (id, full_name, role, phone, facility, language)
  VALUES (
    new.id,
    COALESCE(new.raw_user_meta_data->>'full_name', 'New User'),
    user_role,
    NULLIF(new.raw_user_meta_data->>'phone', ''),
    NULLIF(new.raw_user_meta_data->>'facility', ''),
    COALESCE(new.raw_user_meta_data->>'language', 'en')
  );

  IF user_role = 'patient' THEN
    INSERT INTO public.patients (full_name, phone, village, registered_by)
    VALUES (
      COALESCE(new.raw_user_meta_data->>'full_name', 'New User'),
      NULLIF(new.raw_user_meta_data->>'phone', ''),
      NULLIF(new.raw_user_meta_data->>'facility', ''),
      new.id
    );
  END IF;

  RETURN new;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user();

-- Backfill profiles for users who signed up while the bug was live
INSERT INTO public.profiles (id, full_name, role, phone, facility, language)
SELECT
  u.id,
  COALESCE(u.raw_user_meta_data->>'full_name', split_part(u.email, '@', 1)),
  COALESCE(u.raw_user_meta_data->>'role', 'patient'),
  NULLIF(u.raw_user_meta_data->>'phone', ''),
  NULLIF(u.raw_user_meta_data->>'facility', ''),
  COALESCE(u.raw_user_meta_data->>'language', 'en')
FROM auth.users u
WHERE NOT EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = u.id);

-- Backfill patient records for patient-role users who have none
INSERT INTO public.patients (full_name, phone, village, registered_by)
SELECT
  p.full_name,
  p.phone,
  p.facility,
  p.id
FROM public.profiles p
WHERE p.role = 'patient'
  AND NOT EXISTS (SELECT 1 FROM public.patients pt WHERE pt.registered_by = p.id);

REVOKE EXECUTE ON FUNCTION public.handle_new_user() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.handle_new_user() TO service_role;