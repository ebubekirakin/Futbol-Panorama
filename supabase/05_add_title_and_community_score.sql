-- Migration: Add title and community_score columns to analyses table
-- title: Short title for the analysis
-- community_score: Average score from community evaluations

ALTER TABLE public.analyses 
ADD COLUMN title TEXT,
ADD COLUMN community_score NUMERIC DEFAULT NULL;

-- Add comments to explain the columns
COMMENT ON COLUMN public.analyses.title IS 'Short title/headline for the analysis';
COMMENT ON COLUMN public.analyses.community_score IS 'Average score from community evaluations (calculated from evaluations table)';
