-- Test Bookings Insert
-- This script will test basic insert operations on the bookings table

-- First, let's see the current table structure
SELECT 
    column_name, 
    data_type, 
    is_nullable, 
    column_default
FROM information_schema.columns 
WHERE table_schema = 'public' 
AND table_name = 'bookings'
ORDER BY ordinal_position;

-- Check if there are any existing bookings
SELECT COUNT(*) FROM public.bookings;

-- Check what columns actually exist in parking_slots table
SELECT 
    column_name, 
    data_type, 
    is_nullable
FROM information_schema.columns 
WHERE table_schema = 'public' 
AND table_name = 'parking_slots'
ORDER BY ordinal_position;

-- Check if there are any existing parking slots we can reference
SELECT * FROM public.parking_slots LIMIT 5;

-- Get a valid slot ID to use for testing
SELECT id FROM public.parking_slots LIMIT 1;

-- Check the current user context
SELECT current_user, session_user;

-- Now try the insert with a valid slot ID from the query above
-- Replace 'REPLACE_WITH_ACTUAL_SLOT_ID' with an actual ID from the query above
INSERT INTO public.bookings (
    driver_id, 
    owner_id, 
    slot_id, 
    start_time, 
    end_time, 
    duration, 
    price, 
    status
) VALUES (
    '32815003-11e4-4aca-85e6-32db4194521c',  -- driver_id (your user ID)
    '32815003-11e4-4aca-85e6-32db4194521c',  -- owner_id (same for testing)
    (SELECT id FROM public.parking_slots LIMIT 1),  -- slot_id (using an actual existing ID)
    NOW(),                                     -- start_time
    NOW() + INTERVAL '2 hours',               -- end_time
    '2 hours',                                -- duration
    100.0,                                    -- price
    'pending'                                 -- status
);

-- If the above fails, let's check what the exact error is
-- And also check if we can see any data at all
SELECT * FROM public.bookings LIMIT 5;
