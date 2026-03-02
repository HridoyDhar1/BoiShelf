#!/bin/bash

# Firebase to Supabase Batch Migration Script
# This script applies common Firebase->Supabase conversions to all remaining files

WORKSPACE="/Users/hridoy/Downloads/BoiShelf-main"
BACKUP_DIR="$WORKSPACE/.migration_backups"

# Create backup directory
mkdir -p "$BACKUP_DIR"
echo "Creating backups in $BACKUP_DIR..."

# Function to apply sed replacements
apply_replacements() {
    local file=$1
    
    if [ ! -f "$file" ]; then
        echo "File not found: $file"
        return 1
    fi
    
    # Create backup
    cp "$file" "$BACKUP_DIR/$(basename $file).backup"
    
    echo "Processing: $file"
    
    # Replace auth references
    sed -i '' 's/FirebaseAuth\.instance\.currentUser!\.uid/Supabase.instance.client.auth.currentUser!.id/g' "$file"
    sed -i '' 's/FirebaseAuth\.instance\.currentUser/Supabase.instance.client.auth.currentUser/g' "$file"
    
    # Replace Firestore references
    sed -i '' 's/FirebaseFirestore\.instance/Supabase.instance.client/g' "$file"
    
    # Replace timestamp
    sed -i '' 's/FieldValue\.serverTimestamp()/DateTime.now().toIso8601String()/g' "$file"
    
    # Replace type references
    sed -i '' 's/List<QueryDocumentSnapshot>/List<dynamic>/g' "$file"
    sed -i '' 's/QueryDocumentSnapshot/dynamic/g' "$file"
    sed -i '' 's/QuerySnapshot/List<dynamic>/g' "$file"
    sed -i '' "s/\.data() as Map<String, dynamic>/\/\* already a Map *\//g" "$file"
    
    echo "✓ Completed: $file"
}

# Files to process
files=(
    "$WORKSPACE/lib/feature/Chat/presentation/widget/chat_screen.dart"
    "$WORKSPACE/lib/feature/admin/data/services/admin_firebase_service.dart"
    "$WORKSPACE/lib/feature/audiobook/data/pdf_to_audio_service.dart"
    "$WORKSPACE/lib/feature/audiobook/presentation/screen/pdf_to_audio_converter_screen.dart"
    "$WORKSPACE/lib/feature/explore/presentation/controller/explore_screen_controller.dart"
    "$WORKSPACE/lib/feature/explore/presentation/widget/book_details.dart"
    "$WORKSPACE/lib/feature/explore/presentation/screen/checkout_screen.dart"
    "$WORKSPACE/lib/feature/home/presentation/controller/home_screen_controller.dart"
    "$WORKSPACE/lib/feature/home/presentation/widget/bookpost_card.dart"
    "$WORKSPACE/lib/feature/profile/presentation/controller/buy_history_screen_controller.dart"
    "$WORKSPACE/lib/feature/profile/presentation/controller/profile_screen_controller.dart"
    "$WORKSPACE/lib/feature/profile/presentation/screen/buy_history_screen.dart"
    "$WORKSPACE/lib/feature/profile/presentation/screen/edit_profile.dart"
    "$WORKSPACE/lib/feature/profile/presentation/screen/my_listings_screen.dart"
    "$WORKSPACE/lib/feature/profile/presentation/screen/profile_screen.dart"
    "$WORKSPACE/lib/feature/profile/presentation/screen/saved_items_screen.dart"
    "$WORKSPACE/lib/feature/sell/presentation/controller/sell_screen_controller.dart"
    "$WORKSPACE/lib/feature/sell/presentation/screen/sell_book.dart"
)

# Process each file
for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        apply_replacements "$file"
    fi
done

echo ""
echo "Migration complete!"
echo "Backups saved to: $BACKUP_DIR"

