# Supabase Storage Bucket Setup Guide

## Problem
Storage buckets ("books", "profiles", "audiobooks", "notes") are not being automatically created in Supabase Cloud. The app needs these buckets to store images and other media.

## Solution
Create storage buckets manually in the Supabase Dashboard:

### Steps to Create Buckets

1. **Go to Supabase Dashboard**
   - URL: https://app.supabase.com
   - Log in with your account

2. **Navigate to Storage**
   - Click "Storage" in the left sidebar
   - You'll be in the Storage section

3. **Create Each Required Bucket**
   - Click "New Bucket" (or the + button)
   - Enter bucket name: `books`
   - Check "Public bucket" checkbox (required for image access)
   - Click "Create Bucket"
   
   Repeat for:
   - `profiles` (for user profile images)
   - `audiobooks` (for audiobook files)
   - `notes` (for note PDFs)

### Example: Creating "books" Bucket
```
Bucket name: books
Public bucket: ✓ (checked)
```

After clicking Create, you should see:
```
✅ books (public)
✅ profiles (public)
✅ audiobooks (public)
✅ notes (public)
```

## After Creating Buckets

1. **Restart the Flutter app:**
   ```bash
   cd /Users/hridoy/Downloads/BoiShelf-main
   flutter run -d emulator-5554
   ```

2. **Test uploading a book:**
   - Go to "Sell" screen
   - Add book details
   - Select images
   - Submit → Images should now upload successfully

## What Each Bucket is For
- **books**: Book/audiobook cover images and listing images
- **profiles**: User profile pictures
- **audiobooks**: Audio file storage (MP3, etc.)
- **notes**: PDF files for notes feature

## If You Still Get "Bucket not found" Error
The app has graceful error handling—it will:
1. Try to upload to 'books' bucket
2. Fall back to 'public' bucket if 'books' doesn't exist
3. Allow listing creation even if image upload fails
4. Continue with next image if one fails

But for full functionality, you need the buckets created.

## Verify Buckets Exist
Check Supabase Dashboard → Storage → You should see:
- books
- profiles
- audiobooks
- notes

All marked as "public".
