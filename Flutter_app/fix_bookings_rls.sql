-- Fix Bookings RLS Policies
-- This script will check and recreate the RLS policies for the bookings table

-- First, let's see what policies currently exist
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check 
FROM pg_policies 
WHERE tablename = 'bookings';

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Bookings read by parties" ON public.bookings;
DROP POLICY IF EXISTS "Bookings insert by driver" ON public.bookings;
DROP POLICY IF EXISTS "Bookings update by parties" ON public.bookings;

-- Recreate the policies with proper syntax
CREATE POLICY "Bookings read by parties" ON public.bookings
    FOR SELECT USING (driver_id = auth.uid() OR owner_id = auth.uid());

CREATE POLICY "Bookings insert by driver" ON public.bookings
    FOR INSERT WITH CHECK (driver_id = auth.uid());

CREATE POLICY "Bookings update by parties" ON public.bookings
    FOR UPDATE USING (driver_id = auth.uid() OR owner_id = auth.uid())
    WITH CHECK (driver_id = auth.uid() OR owner_id = auth.uid());

-- Verify the policies were created
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check 
FROM pg_policies 
WHERE tablename = 'bookings';

-- Also check if RLS is enabled
SELECT schemaname, tablename, rowsecurity 
FROM pg_tables 
WHERE tablename = 'bookings';
