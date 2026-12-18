-- Migration: Add last_name_change column to users table
-- This column tracks when a user last changed their name to enforce the 30-day rule

ALTER TABLE public.users 
ADD COLUMN last_name_change TIMESTAMPTZ DEFAULT NULL;

-- Add comment to explain the column
COMMENT ON COLUMN public.users.last_name_change IS 'Timestamp of the last name change. Used to enforce 30-day minimum between name changes to prevent spam and trolling.';
