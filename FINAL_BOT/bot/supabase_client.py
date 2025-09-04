from supabase import create_client


SUPABASE_URL = "https://ihgzpocssuuhmpjjzuyh.supabase.co"
SUPABASE_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImloZ3pwb2Nzc3V1aG1wamp6dXloIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc1NjQ4MTg4NiwiZXhwIjoyMDcyMDU3ODg2fQ.GXH-1DTVy__DIDxFhrZ7v-d2-IzvGgPtvMGkhfVQfR8"


def get_supabase():
    return create_client(SUPABASE_URL, SUPABASE_KEY)


